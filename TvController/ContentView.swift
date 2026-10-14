import SwiftUI

struct ContentView: View {
    let dependencies: AppDependencies

    var body: some View {
        RootView(dependencies: dependencies)
            .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView(dependencies: .preview)
}
