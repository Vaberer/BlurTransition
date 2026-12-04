<picture>
  <source media="(prefers-color-scheme: dark)" srcset="resources/banner-dark.jpg">
  <img alt="BlurTransition: the screen underneath blurs while the next one fades in, for UIKit and SwiftUI" src="resources/banner-light.jpg" width="100%">
</picture>

<p align="center">
  <a href="https://github.com/Vaberer/BlurTransition/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Vaberer/BlurTransition/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <img alt="Platforms" src="https://img.shields.io/badge/iOS%2016%20%7C%20macOS%2013%20(SwiftUI)-blue">
  <img alt="Swift Package Manager" src="https://img.shields.io/badge/SPM-compatible-brightgreen">
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/license-MIT-lightgrey"></a>
</p>

<p align="center">
  <a href="#installation">Installation</a> ·
  <a href="#swiftui">SwiftUI</a> ·
  <a href="#uikit">UIKit</a> ·
  <a href="#example-app">Example app</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

Screen transitions in which the screen underneath blurs while the next one fades and zooms in.
Push and pop with an interactive edge swipe, modals over a blurred screen, and the same look in SwiftUI.
One line to adopt, no subclassing.

```swift
import BlurTransition

navigationController.useBlurTransition()                   // push and pop
presentWithBlur(CardViewController())                       // a modal over the blurred screen
content.blurredOverlay(isPresented: $showsCard) { Card() }  // SwiftUI
```

<p align="center">
  <img width="300" src="resources/demo.gif" alt="The example app: push, an interactive pop, a modal over a blurred screen and the SwiftUI transition">
</p>

## Features

- **Push and pop**: the pushed screen fades in over the blurred previous one, a swipe from the left edge pops interactively and can be cancelled halfway.
- **Modals**: the presenting screen stays visible and blurred under the modal, the blur clears on dismiss.
- **SwiftUI**: `.transition(.blur)` and `.blurredOverlay(isPresented:)`.
- **Interruptible**: built on `UIViewPropertyAnimator`, so any `UIPercentDrivenInteractiveTransition` can drive it.
- **Configurable**: any `UIBlurEffect.Style`, duration, zoom and spring.
- **Swift 6** with strict concurrency, no dependencies.

## Installation

In Xcode choose **File › Add Package Dependencies…** and enter:

```
https://github.com/Vaberer/BlurTransition
```

Or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Vaberer/BlurTransition.git", from: "2.0.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "BlurTransition", package: "BlurTransition"),
    ]),
]
```

| Requirement | Version |
|---|---|
| Xcode | 16 or newer (Swift 6), tested with 27.2 |
| iOS / iPadOS | 16+ |
| macOS | 13+ (the SwiftUI API) |

## SwiftUI

```swift
// A view fades in from a blur and fades out into one.
if showsDetail {
    DetailView()
        .transition(.blur)
}

// Your own radius and zoom
.transition(.blur(radius: 30, scale: 1))

// Blur this view and show something on top of it
MapView()
    .blurredOverlay(isPresented: $showsCard) {
        CardView(close: { showsCard = false })
    }
```

`blurredOverlay` blurs and dims the view underneath, turns off its touches and hides it from VoiceOver while the
overlay is shown. `radius`, `dimming` and `animation` are parameters.

## UIKit

```swift
// Push and pop, with an interactive pop from the left edge
let navigation = UINavigationController(rootViewController: ListViewController())
navigation.useBlurTransition()

// A modal over the blurred screen. Give it a clear or translucent background.
presentWithBlur(CardViewController())
presentWithBlur(CardViewController(), configuration: .dark)   // the dark blur of the 2015 demo
```

<details>
<summary><b>Configuration</b>: blur style, duration, zoom, spring</summary>

```swift
let configuration = BlurTransitionConfiguration(
    blurStyle: .systemUltraThinMaterial,    // any UIBlurEffect.Style
    duration: 0.5,
    scale: 1.1,                             // the zoom of the incoming screen, 1 for none
    dampingRatio: 0.8                       // spring, 1 for no bounce
)
navigationController.useBlurTransition(configuration: configuration)
presentWithBlur(card, configuration: configuration)
```
</details>

<details>
<summary><b>Your own delegates</b>: the animator, the transitioning delegate, the edge swipe</summary>

`useBlurTransition()` makes a `BlurNavigationTransition` the navigation controller's delegate and keeps it alive
as long as the navigation controller. If you already have a delegate, return the animator from it:

```swift
func navigationController(
    _ navigationController: UINavigationController,
    animationControllerFor operation: UINavigationController.Operation,
    from fromVC: UIViewController,
    to toVC: UIViewController
) -> (any UIViewControllerAnimatedTransitioning)? {
    switch operation {
    case .push: BlurTransitionAnimator(direction: .forward)
    case .pop: BlurTransitionAnimator(direction: .backward)
    default: nil
    }
}
```

For a modal without `presentWithBlur`:

```swift
let transition = BlurTransition()           // keep a strong reference, transitioningDelegate is weak
card.modalPresentationStyle = .custom
card.transitioningDelegate = transition
present(card, animated: true)
```

`BlurNavigationTransition` exposes its `popGestureRecognizer`, and `isInteractivePopEnabled` turns the edge swipe off.
</details>

## Example app

[`Example/`](Example) has a UIKit tab (push, interactive pop, modal) and a SwiftUI tab (`.transition(.blur)`,
`.blurredOverlay`). Open `Example/BlurTransitionExample.xcodeproj` and run it. The project is generated by
[XcodeGen](https://github.com/yonaskolb/XcodeGen) from `Example/project.yml`, and its tests run the transitions
in a real window.

## What's new in 2.0

> [!TIP]
> Version 1 (2015) was an Objective-C demo app with a storyboard and code to copy. 2.0 is a Swift package with the
> same idea as a reusable API, for UIKit and SwiftUI. See [CHANGELOG.md](CHANGELOG.md).

## Contributing

Issues and pull requests are welcome. Run the tests with `swift test` (macOS, the SwiftUI part) or
`xcodebuild test -scheme BlurTransition -destination 'platform=iOS Simulator,name=iPhone 17'`.
The README banner is rendered with SwiftUI by [`tools/ReadmeImages`](tools/ReadmeImages):
`swift run --package-path tools/ReadmeImages ReadmeImages resources`.

## License

[MIT](LICENSE), © 2015–2026 Patrik Vaberer.

## Author

Made by [Patrik Vaberer](https://www.linkedin.com/in/vaberer). Version 2.0 was modernized with
[Claude Code](https://claude.com/claude-code).
