import SwiftUI

@main
struct BlurTransitionExampleApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                UIKitDemo()
                    .ignoresSafeArea()
                    .tabItem { Label("UIKit", systemImage: "square.stack.3d.up") }
                SwiftUIDemo()
                    .tabItem { Label("SwiftUI", systemImage: "swift") }
            }
        }
    }
}
