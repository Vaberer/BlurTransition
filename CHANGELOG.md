# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org).

## [2.0.0] - 2026-12-04

The first release as a library. Version 1 was an Objective-C demo app.

### Added
- Swift package (Swift 6, strict concurrency) for iOS 16+, the SwiftUI API also for macOS 13+.
- `BlurTransitionAnimator`: an interruptible `UIViewControllerAnimatedTransitioning` that blurs the screen underneath while the next one fades and zooms in.
- `BlurTransition` and `BlurPresentationController`: modals over a blurred, still visible screen; `presentWithBlur(_:)`.
- `BlurNavigationTransition` and `useBlurTransition()`: push and pop with an interactive pop from the left edge.
- `BlurTransitionConfiguration`: blur style, duration, zoom and spring; `.dark` for the look of the 2015 demo.
- SwiftUI: `AnyTransition.blur`, `.blur(radius:scale:)` and `View.blurredOverlay(isPresented:)`.
- Tests with Swift Testing, GitHub Actions, an example app in UIKit and SwiftUI.

### Removed
- The Objective-C demo project and its storyboard.

[2.0.0]: https://github.com/Vaberer/BlurTransition/releases/tag/2.0.0
