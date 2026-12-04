#if canImport(UIKit)
import UIKit

/// Animates a transition in which the screen underneath blurs while the new screen fades and zooms in.
///
/// Use it from any `UIViewControllerTransitioningDelegate` or `UINavigationControllerDelegate`,
/// or let ``BlurTransition`` and ``BlurNavigationTransition`` do it for you.
/// The animation is interruptible, so it can be driven by a `UIPercentDrivenInteractiveTransition`.
@MainActor
public final class BlurTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    /// Which way the transition goes.
    public enum Direction: Sendable {
        /// Present or push: the old screen blurs, the new one appears on top.
        case forward
        /// Dismiss or pop: the top screen disappears and the blur clears.
        case backward
    }

    public let direction: Direction
    public let configuration: BlurTransitionConfiguration
    /// Whether the animator adds its own blur view between the screens.
    /// `BlurPresentationController` owns the blur for modal presentations, so ``BlurTransition`` turns this off.
    public let animatesBlur: Bool

    private var animator: UIViewPropertyAnimator?

    public init(direction: Direction, configuration: BlurTransitionConfiguration = .default, animatesBlur: Bool = true) {
        self.direction = direction
        self.configuration = configuration
        self.animatesBlur = animatesBlur
    }

    public func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval {
        configuration.duration
    }

    public func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        interruptibleAnimator(using: transitionContext).startAnimation()
    }

    public func interruptibleAnimator(using transitionContext: any UIViewControllerContextTransitioning) -> any UIViewImplicitlyAnimating {
        if let animator { return animator }
        let animator = makeAnimator(using: transitionContext)
        self.animator = animator
        return animator
    }

    public func animationEnded(_ transitionCompleted: Bool) {
        animator = nil
    }

    private func makeAnimator(using context: any UIViewControllerContextTransitioning) -> UIViewPropertyAnimator {
        let container = context.containerView
        let fromView = context.view(forKey: .from)
        let toView = context.view(forKey: .to)
        let blur = UIBlurEffect(style: configuration.blurStyle)
        let zoom = CGAffineTransform(scaleX: configuration.scale, y: configuration.scale)

        let blurView = UIVisualEffectView(effect: nil)
        blurView.frame = container.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurView.isUserInteractionEnabled = false

        let animator = UIViewPropertyAnimator(duration: configuration.duration, dampingRatio: configuration.dampingRatio)

        switch direction {
        case .forward:
            if animatesBlur {
                container.addSubview(blurView)
            }
            if let toView, let toVC = context.viewController(forKey: .to) {
                toView.frame = context.finalFrame(for: toVC)
                toView.alpha = 0
                toView.transform = zoom
                container.addSubview(toView)
            }
            animator.addAnimations {
                blurView.effect = blur
                toView?.alpha = 1
                toView?.transform = .identity
            }
            animator.addCompletion { position in
                blurView.removeFromSuperview()
                toView?.alpha = 1
                toView?.transform = .identity
                let finished = position == .end && !context.transitionWasCancelled
                if !finished { toView?.removeFromSuperview() }
                context.completeTransition(finished)
            }

        case .backward:
            if let toView, let toVC = context.viewController(forKey: .to) {
                toView.frame = context.finalFrame(for: toVC)
                if let fromView {
                    container.insertSubview(toView, belowSubview: fromView)
                } else {
                    container.addSubview(toView)
                }
            }
            if animatesBlur {
                blurView.effect = blur
                if let fromView {
                    container.insertSubview(blurView, belowSubview: fromView)
                } else {
                    container.addSubview(blurView)
                }
            }
            animator.addAnimations {
                blurView.effect = nil
                fromView?.alpha = 0
                fromView?.transform = zoom
            }
            animator.addCompletion { position in
                blurView.removeFromSuperview()
                let finished = position == .end && !context.transitionWasCancelled
                context.completeTransition(finished)
                // UIKit has removed the view of a finished transition by now, so this is not visible.
                // It leaves the view ready in case the same view controller is shown again.
                fromView?.alpha = 1
                fromView?.transform = .identity
            }
        }
        return animator
    }
}
#endif
