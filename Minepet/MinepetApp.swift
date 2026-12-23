import AppFeature
import SwiftUI

@main
struct MinepetApp: App {
    private let container = AppContainer.live()

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
    }
}
