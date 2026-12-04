#if canImport(UIKit)
import UIKit

/// How a blur transition looks: the blur style, the timing and the scale of the incoming screen.
public struct BlurTransitionConfiguration: Sendable, Equatable {
    /// The blur that covers the screen underneath.
    public var blurStyle: UIBlurEffect.Style
    /// The duration of the transition in seconds.
    public var duration: TimeInterval
    /// The scale the incoming screen starts at (and the outgoing one ends at). `1` turns the zoom off.
    public var scale: CGFloat
    /// The spring damping, from `0` (bouncy) to `1` (no bounce).
    public var dampingRatio: CGFloat

    public init(
        blurStyle: UIBlurEffect.Style = .systemThinMaterial,
        duration: TimeInterval = 0.45,
        scale: CGFloat = 1.06,
        dampingRatio: CGFloat = 0.9
    ) {
        self.blurStyle = blurStyle
        self.duration = duration
        self.scale = scale
        self.dampingRatio = dampingRatio
    }

    /// The system thin material, 0.45 s, a slight zoom.
    public static let `default` = BlurTransitionConfiguration()

    /// The dark blur of the 2015 demo.
    public static let dark = BlurTransitionConfiguration(blurStyle: .dark)
}
#endif
