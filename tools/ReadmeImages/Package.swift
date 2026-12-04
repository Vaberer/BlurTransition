// swift-tools-version: 6.0
// Renders the README banner (JPEG) (light and dark) with SwiftUI's ImageRenderer.
// Usage from the repository root: swift run --package-path tools/ReadmeImages ReadmeImages resources
import PackageDescription

let package = Package(
    name: "ReadmeImages",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "ReadmeImages"),
    ]
)
