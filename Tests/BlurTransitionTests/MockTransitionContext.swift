#if canImport(UIKit)
import UIKit

/// A transition context that runs an animator outside of UIKit's own transitions.
@MainActor
final class MockTransitionContext: NSObject, UIViewControllerContextTransitioning {
    let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
    let fromViewController: UIViewController
    let toViewController: UIViewController
    var isAnimated: Bool { true }
    var isInteractive: Bool { false }
    var transitionWasCancelled = false
    var presentationStyle: UIModalPresentationStyle
    var targetTransform: CGAffineTransform { .identity }

    private(set) var completed: Bool?

    init(from: UIViewController, to: UIViewController, presentationStyle: UIModalPresentationStyle = .none) {
        fromViewController = from
        toViewController = to
        self.presentationStyle = presentationStyle
        super.init()
    }

    /// Waits until the animator calls `completeTransition`, at most 5 seconds.
    /// Returns `nil` if it was not called.
    func waitForCompletion() async -> Bool? {
        for _ in 0..<250 where completed == nil {
            try? await Task.sleep(for: .milliseconds(20))
        }
        return completed
    }

    func updateInteractiveTransition(_ percentComplete: CGFloat) {}
    func finishInteractiveTransition() {}
    func cancelInteractiveTransition() { transitionWasCancelled = true }
    func pauseInteractiveTransition() {}

    func completeTransition(_ didComplete: Bool) {
        completed = didComplete
    }

    func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? {
        switch key {
        case .from: fromViewController
        case .to: toViewController
        default: nil
        }
    }

    func view(forKey key: UITransitionContextViewKey) -> UIView? {
        switch key {
        case .from: fromViewController.view
        case .to: toViewController.view
        default: nil
        }
    }

    func initialFrame(for vc: UIViewController) -> CGRect { containerView.bounds }
    func finalFrame(for vc: UIViewController) -> CGRect { containerView.bounds }
}
#endif
