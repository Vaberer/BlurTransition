#if canImport(UIKit)
import UIKit

/// Blur transitions for push and pop in a `UINavigationController`, with an interactive pop
/// from the left screen edge.
///
/// ```swift
/// navigationController.useBlurTransition()
/// ```
///
/// It becomes the navigation controller's delegate. If you need your own delegate, call
/// ``navigationController(_:animationControllerFor:from:to:)`` and
/// ``navigationController(_:interactionControllerFor:)`` from it.
@MainActor
public final class BlurNavigationTransition: NSObject, UINavigationControllerDelegate, UIGestureRecognizerDelegate {
    public var configuration: BlurTransitionConfiguration
    /// Whether a swipe from the left edge pops the top view controller.
    public var isInteractivePopEnabled = true

    /// The edge swipe that drives the interactive pop.
    public private(set) lazy var popGestureRecognizer: UIScreenEdgePanGestureRecognizer = {
        let recognizer = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(handlePopGesture(_:)))
        recognizer.edges = .left
        recognizer.delegate = self
        return recognizer
    }()

    private weak var navigationController: UINavigationController?
    private var interaction: UIPercentDrivenInteractiveTransition?

    public init(configuration: BlurTransitionConfiguration = .default) {
        self.configuration = configuration
    }

    /// Becomes the delegate of `navigationController`, adds the edge swipe and stays alive
    /// as long as the navigation controller.
    public func attach(to navigationController: UINavigationController) {
        self.navigationController = navigationController
        navigationController.delegate = self
        navigationController.view.addGestureRecognizer(popGestureRecognizer)
        // The system back swipes would take the touches but cannot drive a custom animation.
        navigationController.interactivePopGestureRecognizer?.require(toFail: popGestureRecognizer)
        if #available(iOS 26, *) {
            navigationController.interactiveContentPopGestureRecognizer?.require(toFail: popGestureRecognizer)
        }
        AssociatedObject.retain(self, by: navigationController)
    }

    // MARK: UINavigationControllerDelegate

    public func navigationController(
        _ navigationController: UINavigationController,
        animationControllerFor operation: UINavigationController.Operation,
        from fromVC: UIViewController,
        to toVC: UIViewController
    ) -> (any UIViewControllerAnimatedTransitioning)? {
        switch operation {
        case .push: BlurTransitionAnimator(direction: .forward, configuration: configuration)
        case .pop: BlurTransitionAnimator(direction: .backward, configuration: configuration)
        default: nil
        }
    }

    public func navigationController(
        _ navigationController: UINavigationController,
        interactionControllerFor animationController: any UIViewControllerAnimatedTransitioning
    ) -> (any UIViewControllerInteractiveTransitioning)? {
        interaction
    }

    // MARK: Interactive pop

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === popGestureRecognizer, let navigationController else { return true }
        return isInteractivePopEnabled
            && navigationController.viewControllers.count > 1
            && navigationController.transitionCoordinator == nil
    }

    @objc private func handlePopGesture(_ recognizer: UIScreenEdgePanGestureRecognizer) {
        guard let view = recognizer.view else { return }
        let width = max(view.bounds.width, 1)
        let progress = min(max(recognizer.translation(in: view).x / width, 0), 1)

        switch recognizer.state {
        case .began:
            interaction = UIPercentDrivenInteractiveTransition()
            navigationController?.popViewController(animated: true)
        case .changed:
            interaction?.update(progress)
        case .ended:
            let velocity = recognizer.velocity(in: view).x
            if Self.shouldFinishPop(progress: progress, velocity: velocity) {
                interaction?.finish()
            } else {
                interaction?.cancel()
            }
            interaction = nil
        default:
            interaction?.cancel()
            interaction = nil
        }
    }

    /// Finish the pop past half of the screen, or on a quick swipe to the right.
    static func shouldFinishPop(progress: CGFloat, velocity: CGFloat) -> Bool {
        if velocity > 600 { return true }
        if velocity < -300 { return false }
        return progress > 0.5
    }
}

extension UINavigationController {
    /// Uses blur transitions for push and pop, with an interactive pop from the left edge.
    @discardableResult
    public func useBlurTransition(configuration: BlurTransitionConfiguration = .default) -> BlurNavigationTransition {
        let transition = BlurNavigationTransition(configuration: configuration)
        transition.attach(to: self)
        return transition
    }
}
#endif
