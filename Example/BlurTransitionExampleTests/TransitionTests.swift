import BlurTransition
import Testing
import UIKit

/// Real transitions in the example app's window, which unit tests without a host app cannot show.
@MainActor
@Suite("Transitions in a window", .serialized)
struct TransitionTests {
    let fast = BlurTransitionConfiguration(duration: 0.1)

    private func makeWindow(root: UIViewController) throws -> UIWindow {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = root
        window.makeKeyAndVisible()
        return window
    }

    @Test func presentAndDismissWithBlur() async throws {
        let root = UIViewController()
        let window = try makeWindow(root: root)
        defer { window.isHidden = true }

        let modal = UIViewController()
        await withCheckedContinuation { continuation in
            root.presentWithBlur(modal, configuration: fast) { continuation.resume() }
        }
        #expect(root.presentedViewController === modal)
        let presentation = try #require(modal.presentationController as? BlurPresentationController)
        #expect(presentation.blurView.superview != nil)
        #expect(presentation.blurView.effect != nil)
        #expect(root.view.window === window, "the presenting screen stays visible under the blur")

        await withCheckedContinuation { continuation in
            modal.dismiss(animated: true) { continuation.resume() }
        }
        #expect(root.presentedViewController == nil)
        #expect(presentation.blurView.superview == nil)
    }

    @Test func pushAndPop() async throws {
        let first = UIViewController(), second = UIViewController()
        let navigation = UINavigationController(rootViewController: first)
        navigation.useBlurTransition(configuration: fast)
        let window = try makeWindow(root: navigation)
        defer { window.isHidden = true }

        try await waitUntil { first.view.window != nil }

        navigation.pushViewController(second, animated: true)
        #expect(navigation.transitionCoordinator != nil, "the push is animated")
        try await waitUntil { navigation.transitionCoordinator == nil }
        #expect(navigation.topViewController === second)
        #expect(second.view.alpha == 1)

        navigation.popViewController(animated: true)
        try await waitUntil { navigation.transitionCoordinator == nil }
        #expect(navigation.topViewController === first)
        #expect(first.view.window === window)
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        for _ in 0..<100 where !condition() {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(condition())
    }
}
