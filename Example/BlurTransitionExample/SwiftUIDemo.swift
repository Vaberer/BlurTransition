import BlurTransition
import SwiftUI

/// The SwiftUI side: `.blurredOverlay` and `.transition(.blur)`.
struct SwiftUIDemo: View {
    @State private var showsCard = false
    @State private var showsValley = false

    var body: some View {
        ZStack {
            if showsValley {
                Poster.siliconValley
                    .transition(.blur)
            } else {
                Poster.sanFrancisco
                    .transition(.blur)
            }
            VStack(spacing: 12) {
                Spacer()
                Button("Switch city") {
                    withAnimation(.smooth(duration: 0.6)) { showsValley.toggle() }
                }
                Button("Show card") { showsCard = true }
            }
            .demoButtonStyle()
            .controlSize(.large)
            .padding(.bottom, 56)
        }
        .blurredOverlay(isPresented: $showsCard) {
            VStack(spacing: 20) {
                Text("Blurred overlay")
                    .font(.largeTitle.bold())
                Text("`.blurredOverlay(isPresented:)` blurs the view underneath and fades this in.")
                    .multilineTextAlignment(.center)
                Button("Close") { showsCard = false }
                    .demoButtonStyle()
                    .controlSize(.large)
            }
            .foregroundStyle(.white)
            .padding(32)
        }
    }
}

#Preview {
    SwiftUIDemo()
}

private extension View {
    @ViewBuilder func demoButtonStyle() -> some View {
        if #available(iOS 26, *) {
            buttonStyle(.glass)
        } else {
            buttonStyle(.bordered).tint(.white)
        }
    }
}
