#if canImport(UIKit)
import ObjectiveC
import UIKit

/// A transitioning delegate for modal presentations: the presenting screen blurs and stays visible
/// under the presented one.
///
/// ```swift
/// let transition = BlurTransition()   // keep a strong reference, transitioningDelegate is weak
/// controller.modalPresentationStyle = .custom
/// controller.transitioningDelegate = transition
/// present(controller, animated: true)
/// ```
///
/// Or let ``UIKit/UIViewController/presentWithBlur(_:configuration:animated:completion:)`` keep the reference.
@MainActor
public final class BlurTransition: NSObject, UIViewControllerTransitioningDelegate {
    public var configuration: BlurTransitionConfiguration

    public init(configuration: BlurTransitionConfiguration = .default) {
        self.configuration = configuration
    }

    public func animationController(
        forPresented presented: UIViewController,
        presenting: UIViewController,
        source: UIViewController
    ) -> (any UIViewControllerAnimatedTransitioning)? {
        BlurTransitionAnimator(direction: .forward, configuration: configuration, animatesBlur: false)
    }

    public func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        BlurTransitionAnimator(direction: .backward, configuration: configuration, animatesBlur: false)
    }

    public func presentationController(
        forPresented presented: UIViewController,
        presenting: UIViewController?,
        source: UIViewController
    ) -> UIPresentationController? {
        BlurPresentationController(presentedViewController: presented, presenting: presenting, configuration: configuration)
    }
}

extension UIViewController {
    /// Presents a view controller over a blurred copy of the current screen.
    ///
    /// Sets `modalPresentationStyle` to `.custom` and a ``BlurTransition`` as the transitioning delegate,
    /// and keeps the delegate alive as long as `viewController`.
    public func presentWithBlur(
        _ viewController: UIViewController,
        configuration: BlurTransitionConfiguration = .default,
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        let transition = BlurTransition(configuration: configuration)
        viewController.modalPresentationStyle = .custom
        viewController.transitioningDelegate = transition
        AssociatedObject.retain(transition, by: viewController)
        present(viewController, animated: animated, completion: completion)
    }
}

/// Keeps a transition object alive as long as the object it belongs to.
enum AssociatedObject {
    private nonisolated(unsafe) static var key: UInt8 = 0

    static func retain(_ value: AnyObject, by owner: AnyObject) {
        objc_setAssociatedObject(owner, &key, value, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    static func value(of owner: AnyObject) -> AnyObject? {
        objc_getAssociatedObject(owner, &key) as AnyObject?
    }
}
#endif
