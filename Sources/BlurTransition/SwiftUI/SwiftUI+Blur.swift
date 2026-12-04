import SwiftUI

extension AnyTransition {
    /// The view fades in from a blur and a slight zoom, and fades out the same way.
    public static var blur: AnyTransition { blur() }

    /// The view fades in from a blur and a slight zoom, and fades out the same way.
    /// - Parameters:
    ///   - radius: The blur radius at the start of the insertion and the end of the removal.
    ///   - scale: The scale at the start of the insertion and the end of the removal. `1` turns the zoom off.
    public static func blur(radius: CGFloat = 20, scale: CGFloat = 1.06) -> AnyTransition {
        .modifier(
            active: BlurFadeModifier(radius: radius, opacity: 0, scale: scale),
            identity: BlurFadeModifier(radius: 0, opacity: 1, scale: 1)
        )
    }
}

/// The state of a view during ``SwiftUI/AnyTransition/blur``.
struct BlurFadeModifier: ViewModifier {
    let radius: CGFloat
    let opacity: Double
    let scale: CGFloat

    func body(content: Content) -> some View {
        content
            .blur(radius: radius)
            .opacity(opacity)
            .scaleEffect(scale)
    }
}

extension View {
    /// Shows `overlay` on top of this view and blurs this view underneath, like ``BlurTransition`` in UIKit.
    ///
    /// ```swift
    /// MapView()
    ///     .blurredOverlay(isPresented: $showsDetail) {
    ///         DetailCard(close: { showsDetail = false })
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - isPresented: Whether the overlay is shown. The change is animated.
    ///   - radius: The blur radius of this view while the overlay is shown.
    ///   - dimming: The opacity of a black layer over the blurred view, `0` for none.
    ///   - animation: The animation for showing and hiding.
    ///   - overlay: The content to show on top.
    public func blurredOverlay<Overlay: View>(
        isPresented: Binding<Bool>,
        radius: CGFloat = 16,
        dimming: Double = 0.15,
        animation: Animation = .spring(response: 0.45, dampingFraction: 0.9),
        @ViewBuilder overlay: @escaping () -> Overlay
    ) -> some View {
        modifier(BlurredOverlayModifier(
            isPresented: isPresented.wrappedValue,
            radius: radius,
            dimming: dimming,
            animation: animation,
            overlay: overlay
        ))
    }
}

struct BlurredOverlayModifier<Overlay: View>: ViewModifier {
    let isPresented: Bool
    let radius: CGFloat
    let dimming: Double
    let animation: Animation
    let overlay: () -> Overlay

    func body(content: Content) -> some View {
        content
            .blur(radius: isPresented ? radius : 0)
            .overlay {
                Color.black
                    .opacity(isPresented ? dimming : 0)
                    .ignoresSafeArea()
            }
            .allowsHitTesting(!isPresented)
            .accessibilityHidden(isPresented)
            .overlay {
                if isPresented {
                    overlay()
                        .transition(.blur)
                }
            }
            .animation(animation, value: isPresented)
    }
}
