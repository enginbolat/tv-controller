import AppIntents
import SwiftUI

@main
struct TvControllerApp: App {
    @State private var dependencies: AppDependencies

    init() {
        let deps = AppDependencies.live()
        SiriTVExecutor.sharedController = deps.androidTV
        _dependencies = State(initialValue: deps)
        TvControllerShortcuts.updateAppShortcutParameters()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(dependencies: dependencies)
        }
    }
}
