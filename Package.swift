// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BlurTransition",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        .library(name: "BlurTransition", targets: ["BlurTransition"]),
    ],
    targets: [
        .target(name: "BlurTransition"),
        .testTarget(
            name: "BlurTransitionTests",
            dependencies: ["BlurTransition"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
