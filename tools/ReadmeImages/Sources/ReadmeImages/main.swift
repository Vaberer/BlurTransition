// Renders resources/banner-{light,dark}.jpg (1280×640 at 2x, also the social preview).
// JPEG, because the gradients and the blur make a PNG of several megabytes.

import AppKit
import SwiftUI

struct Palette {
    let dark: Bool
    var bg: Color { dark ? Color(red: 0.05, green: 0.07, blue: 0.09) : Color(red: 0.97, green: 0.97, blue: 0.98) }
    var card: Color { dark ? Color(red: 0.09, green: 0.11, blue: 0.14) : .white }
    var stroke: Color { dark ? Color.white.opacity(0.08) : Color.black.opacity(0.07) }
    var text: Color { dark ? Color(white: 0.94) : Color(white: 0.1) }
    var secondary: Color { dark ? Color(white: 0.62) : Color(white: 0.4) }
    let accent = Color(red: 0.36, green: 0.36, blue: 0.95)
}

/// The city poster of the example app.
struct Poster: View {
    var title: String
    var colors: [Color]
    var sun: Color

    let size = CGSize(width: 220, height: 460)

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
            Circle().fill(sun.gradient)
                .frame(width: size.width * 0.55, height: size.width * 0.55)
                .position(x: size.width * 0.68, y: size.height * 0.4)
            Skyline().fill(.black.opacity(0.75)).frame(height: size.height * 0.34)
            Text(title)
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(radius: 4)
                .position(x: size.width / 2, y: size.height * 0.2)
        }
        .frame(width: size.width, height: size.height)
    }
}

struct Skyline: Shape {
    func path(in rect: CGRect) -> Path {
        let heights: [CGFloat] = [0.4, 0.7, 0.55, 0.9, 0.35, 0.75, 1, 0.5, 0.65, 0.3, 0.8, 0.45]
        let width = rect.width / CGFloat(heights.count)
        var path = Path()
        for (index, height) in heights.enumerated() {
            path.addRect(CGRect(x: rect.minX + CGFloat(index) * width, y: rect.maxY - rect.height * height,
                                width: width * 0.86, height: rect.height * height))
        }
        return path
    }
}

let sanFrancisco = Poster(title: "San Francisco", colors: [.indigo, .pink, .orange], sun: .yellow)

/// A phone frame around some content.
struct Phone<Content: View>: View {
    let p: Palette
    @ViewBuilder var content: Content
    var body: some View {
        content
            .frame(width: 220, height: 460)
            .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous).stroke(p.dark ? Color.white.opacity(0.18) : Color.black.opacity(0.12), lineWidth: 6))
            .shadow(color: .black.opacity(p.dark ? 0.5 : 0.18), radius: 24, y: 12)
    }
}

struct Banner: View {
    let p: Palette
    var body: some View {
        HStack(spacing: 40) {
            VStack(alignment: .leading, spacing: 22) {
                Image(systemName: "square.2.layers.3d.top.filled")
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 76, height: 76)
                    .background(LinearGradient(colors: [p.accent, .pink], startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                Text("BlurTransition")
                    .font(.system(size: 60, weight: .bold, design: .rounded))
                    .foregroundStyle(p.text)
                Text("The screen underneath blurs while the next\none fades in. For UIKit and SwiftUI.")
                    .font(.system(size: 26))
                    .foregroundStyle(p.secondary)
                    .lineSpacing(6)
                HStack(spacing: 10) {
                    chip("Push · Pop · Modal"); chip("SwiftUI"); chip("Swift 6")
                }
                .padding(.top, 6)
            }
            .frame(width: 560, alignment: .leading)

            HStack(spacing: -24) {
                Phone(p: p) { sanFrancisco }
                    .rotationEffect(.degrees(-4))
                Phone(p: p) {
                    ZStack {
                        sanFrancisco.blur(radius: 14).scaleEffect(1.15)
                        Color.black.opacity(0.3)
                        VStack(spacing: 10) {
                            Text("Blurred modal").font(.system(size: 22, weight: .bold))
                            Text("The screen underneath\nstays visible.").font(.system(size: 14)).multilineTextAlignment(.center).opacity(0.85)
                            Text("Close").font(.system(size: 14, weight: .medium))
                                .padding(.horizontal, 18).padding(.vertical, 7)
                                .background(.white.opacity(0.25), in: Capsule())
                                .padding(.top, 4)
                        }
                        .foregroundStyle(.white)
                    }
                }
                .rotationEffect(.degrees(4))
                .offset(y: 20)
            }
            .frame(width: 520)
        }
        .padding(.horizontal, 70)
        .frame(width: 1280, height: 640)
        .background(p.bg)
    }

    func chip(_ s: String) -> some View {
        Text(s).font(.system(size: 17, weight: .medium)).foregroundStyle(p.text)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(p.card, in: Capsule()).overlay(Capsule().stroke(p.stroke))
    }
}

@MainActor func save(_ view: some View, _ name: String) {
    let renderer = ImageRenderer(content: view)
    renderer.scale = 2
    let rep = NSBitmapImageRep(cgImage: renderer.cgImage!)
    try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.85])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1] + "/" + name))
}

await MainActor.run {
    for dark in [false, true] {
        save(Banner(p: Palette(dark: dark)), "banner-\(dark ? "dark" : "light").jpg")
    }
}
