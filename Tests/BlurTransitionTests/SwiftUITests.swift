import SwiftUI
import Testing
@testable import BlurTransition

@MainActor
@Suite("SwiftUI")
struct SwiftUITests {
    @Test func blurFadeModifierStates() {
        let active = BlurFadeModifier(radius: 20, opacity: 0, scale: 1.06)
        #expect(active.radius == 20)
        #expect(active.opacity == 0)
        let identity = BlurFadeModifier(radius: 0, opacity: 1, scale: 1)
        #expect(identity.scale == 1)
    }

    @Test func transitionsCompile() {
        _ = AnyTransition.blur
        _ = AnyTransition.blur(radius: 8, scale: 1)
        _ = Text("a").transition(.blur)
    }

    @Test func blurredOverlayChangesTheRenderedView() throws {
        let hidden = try render(presented: false)
        let shown = try render(presented: true)
        #expect(hidden != shown, "the view is blurred and the overlay is drawn on top")
    }

    private func render(presented: Bool) throws -> Data {
        let view = HStack(spacing: 0) {
            Color.red
            Color.blue
        }
        .frame(width: 40, height: 20)
        .blurredOverlay(isPresented: .constant(presented)) {
            Circle().fill(.white).frame(width: 6, height: 6)
        }
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try #require(renderer.cgImage)
        let data = try #require(image.dataProvider?.data as Data?)
        return data
    }
}
