import SwiftUI

/// A colorful city poster, so there is something to blur.
struct Poster: View {
    var title: String
    var colors: [Color]
    var sun: Color = .yellow

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack(alignment: .bottom) {
                LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
                Circle()
                    .fill(sun.gradient)
                    .frame(width: size.width * 0.55)
                    .position(x: size.width * 0.68, y: size.height * 0.38)
                Skyline()
                    .fill(.black.opacity(0.75))
                    .frame(height: size.height * 0.34)
                Text(title)
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(radius: 8)
                    .position(x: size.width / 2, y: size.height * 0.2)
            }
        }
        .ignoresSafeArea()
        .accessibilityElement()
        .accessibilityLabel(title)
    }

    static let sanFrancisco = Poster(title: "San Francisco", colors: [.indigo, .pink, .orange])
    static let siliconValley = Poster(title: "Silicon Valley", colors: [.teal, .mint, .green], sun: .white)
}

private struct Skyline: Shape {
    func path(in rect: CGRect) -> Path {
        let heights: [CGFloat] = [0.4, 0.7, 0.55, 0.9, 0.35, 0.75, 1, 0.5, 0.65, 0.3, 0.8, 0.45]
        let width = rect.width / CGFloat(heights.count)
        var path = Path()
        for (index, height) in heights.enumerated() {
            path.addRect(CGRect(
                x: rect.minX + CGFloat(index) * width,
                y: rect.maxY - rect.height * height,
                width: width * 0.86,
                height: rect.height * height
            ))
        }
        return path
    }
}
