import ManderleyPresentation
import SwiftUI

@main
struct ManderleyApp: App {
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            MacListView(
                viewModel: dependencies.makeMacList(),
                makeEditor: dependencies.makeEditor,
                makeSession: dependencies.makeSession
            ) { viewModel in
                dependencies.makeRemoteScreen(for: viewModel)
            }
        }
    }
}
