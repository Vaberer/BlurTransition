#if canImport(UIKit)
import UIKit

/// Keeps the presenting screen visible and blurred under a modal view controller.
///
/// The blur appears with the presentation and clears with the dismissal. Give the presented view controller
/// a clear (or translucent) background so the blurred screen shows through.
@MainActor
public final class BlurPresentationController: UIPresentationController {
    public let configuration: BlurTransitionConfiguration

    /// The blur view between the presenting and the presented screen.
    public let blurView: UIVisualEffectView = {
        let view = UIVisualEffectView(effect: nil)
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        return view
    }()

    public init(
        presentedViewController: UIViewController,
        presenting presentingViewController: UIViewController?,
        configuration: BlurTransitionConfiguration = .default
    ) {
        self.configuration = configuration
        super.init(presentedViewController: presentedViewController, presenting: presentingViewController)
    }

    override public var shouldRemovePresentersView: Bool { false }

    override public func presentationTransitionWillBegin() {
        guard let containerView else { return }
        blurView.frame = containerView.bounds
        containerView.insertSubview(blurView, at: 0)
        let effect = UIBlurEffect(style: configuration.blurStyle)
        animateAlongside { [blurView] in blurView.effect = effect }
    }

    override public func presentationTransitionDidEnd(_ completed: Bool) {
        if !completed { blurView.removeFromSuperview() }
    }

    override public func dismissalTransitionWillBegin() {
        animateAlongside { [blurView] in blurView.effect = nil }
    }

    override public func dismissalTransitionDidEnd(_ completed: Bool) {
        if completed {
            blurView.removeFromSuperview()
        } else {
            blurView.effect = UIBlurEffect(style: configuration.blurStyle)
        }
    }

    override public func containerViewWillLayoutSubviews() {
        super.containerViewWillLayoutSubviews()
        if let containerView { blurView.frame = containerView.bounds }
        presentedView?.frame = frameOfPresentedViewInContainerView
    }

    private func animateAlongside(_ animations: @escaping @MainActor () -> Void) {
        if let coordinator = presentedViewController.transitionCoordinator {
            coordinator.animate(alongsideTransition: { _ in animations() })
        } else {
            animations()
        }
    }
}
#endif
