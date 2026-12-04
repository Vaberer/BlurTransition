#if canImport(UIKit)
import Testing
import UIKit
@testable import BlurTransition

@MainActor
@Suite("UIKit", .timeLimit(.minutes(1)))
struct UIKitTests {
    let fast = BlurTransitionConfiguration(blurStyle: .dark, duration: 0.05, scale: 1.1, dampingRatio: 1)

    @Test func defaultConfiguration() {
        let configuration = BlurTransitionConfiguration.default
        #expect(configuration.blurStyle == .systemThinMaterial)
        #expect(configuration.duration == 0.45)
        #expect(configuration.scale == 1.06)
        #expect(BlurTransitionConfiguration.dark.blurStyle == .dark)
    }

    @Test func durationComesFromConfiguration() {
        let animator = BlurTransitionAnimator(direction: .forward, configuration: fast)
        #expect(animator.transitionDuration(using: nil) == 0.05)
    }

    @Test func forwardAddsBlurAndShowsTheNewScreen() async {
        let from = UIViewController(), to = UIViewController()
        let context = MockTransitionContext(from: from, to: to)
        context.containerView.addSubview(from.view)
        let animator = BlurTransitionAnimator(direction: .forward, configuration: fast)

        animator.animateTransition(using: context)
        let blurView = context.containerView.subviews.compactMap { $0 as? UIVisualEffectView }.first
        #expect(blurView != nil, "the blur sits between the screens while animating")
        #expect(context.containerView.subviews.last === to.view)

        #expect(await context.waitForCompletion() == true)
        #expect(!context.containerView.subviews.contains { $0 is UIVisualEffectView })
        #expect(to.view.superview === context.containerView)
        #expect(to.view.alpha == 1)
        #expect(to.view.transform == .identity)
        #expect(to.view.frame == context.containerView.bounds)
    }

    @Test func backwardPutsTheOldScreenBack() async {
        let from = UIViewController(), to = UIViewController()
        let context = MockTransitionContext(from: from, to: to)
        context.containerView.addSubview(from.view)
        let animator = BlurTransitionAnimator(direction: .backward, configuration: fast)

        animator.animateTransition(using: context)
        let subviews = context.containerView.subviews
        #expect(subviews.first === to.view)
        #expect(subviews[1] is UIVisualEffectView)
        #expect(subviews.last === from.view)

        #expect(await context.waitForCompletion() == true)
        #expect(!context.containerView.subviews.contains { $0 is UIVisualEffectView })
        #expect(from.view.alpha == 1, "the view is reset in case it is shown again")
    }

    @Test func cancelledForwardTransitionRemovesTheNewScreen() async throws {
        let from = UIViewController(), to = UIViewController()
        let context = MockTransitionContext(from: from, to: to)
        context.containerView.addSubview(from.view)
        let animator = BlurTransitionAnimator(direction: .forward, configuration: BlurTransitionConfiguration(duration: 1))

        let interruptible = try #require(animator.interruptibleAnimator(using: context) as? UIViewPropertyAnimator)
        #expect(animator.interruptibleAnimator(using: context) === interruptible, "the same animator for the whole transition")
        interruptible.pauseAnimation()
        interruptible.fractionComplete = 0.4
        context.cancelInteractiveTransition()
        interruptible.isReversed = true
        interruptible.continueAnimation(withTimingParameters: nil, durationFactor: 0.05)

        #expect(await context.waitForCompletion() == false)
        #expect(to.view.superview == nil)
        #expect(from.view.superview === context.containerView)
    }

    @Test func modalAnimatorLeavesTheBlurToThePresentationController() {
        let from = UIViewController(), to = UIViewController()
        let context = MockTransitionContext(from: from, to: to, presentationStyle: .custom)
        BlurTransitionAnimator(direction: .forward, configuration: fast, animatesBlur: false)
            .animateTransition(using: context)
        #expect(!context.containerView.subviews.contains { $0 is UIVisualEffectView })
    }

    @Test func transitioningDelegate() throws {
        let transition = BlurTransition(configuration: fast)
        let presented = UIViewController(), presenting = UIViewController()

        let present = try #require(transition.animationController(forPresented: presented, presenting: presenting, source: presenting) as? BlurTransitionAnimator)
        #expect(present.direction == .forward)
        #expect(!present.animatesBlur)
        #expect(present.configuration == fast)

        let dismiss = try #require(transition.animationController(forDismissed: presented) as? BlurTransitionAnimator)
        #expect(dismiss.direction == .backward)

        let controller = try #require(transition.presentationController(forPresented: presented, presenting: presenting, source: presenting) as? BlurPresentationController)
        #expect(controller.configuration == fast)
        #expect(!controller.shouldRemovePresentersView, "the blurred screen stays visible")
    }

    @Test func navigationDelegate() throws {
        let navigation = UINavigationController()
        let transition = navigation.useBlurTransition(configuration: fast)
        #expect(navigation.delegate === transition)
        #expect(navigation.view.gestureRecognizers?.contains(transition.popGestureRecognizer) == true)

        let a = UIViewController(), b = UIViewController()
        let push = try #require(transition.navigationController(navigation, animationControllerFor: .push, from: a, to: b) as? BlurTransitionAnimator)
        #expect(push.direction == .forward)
        #expect(push.animatesBlur)
        let pop = try #require(transition.navigationController(navigation, animationControllerFor: .pop, from: b, to: a) as? BlurTransitionAnimator)
        #expect(pop.direction == .backward)
        #expect(transition.navigationController(navigation, animationControllerFor: .none, from: a, to: b) == nil)
        #expect(transition.navigationController(navigation, interactionControllerFor: push) == nil, "interactive only while swiping")
    }

    @Test func navigationTransitionLivesAsLongAsTheNavigationController() {
        weak var weakTransition: BlurNavigationTransition?
        let navigation = UINavigationController()
        do {
            weakTransition = navigation.useBlurTransition()
        }
        #expect(weakTransition != nil)
        #expect(navigation.delegate === weakTransition)
    }

    @Test func edgeSwipeOnlyPopsWhenThereIsSomethingToPop() {
        let navigation = UINavigationController(rootViewController: UIViewController())
        let transition = navigation.useBlurTransition()
        #expect(!transition.gestureRecognizerShouldBegin(transition.popGestureRecognizer))
        navigation.setViewControllers([UIViewController(), UIViewController()], animated: false)
        #expect(transition.gestureRecognizerShouldBegin(transition.popGestureRecognizer))
        transition.isInteractivePopEnabled = false
        #expect(!transition.gestureRecognizerShouldBegin(transition.popGestureRecognizer))
    }

    @Test(arguments: [
        (0.6, 0.0, true),
        (0.4, 0.0, false),
        (0.2, 900.0, true),
        (0.8, -500.0, false),
    ])
    func popFinishes(progress: CGFloat, velocity: CGFloat, finishes: Bool) {
        #expect(BlurNavigationTransition.shouldFinishPop(progress: progress, velocity: velocity) == finishes)
    }
}
#endif
