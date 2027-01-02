import SwiftUI
import UIKit

/// Hides every safe area, the keyboard's included, from its content.
///
/// The VNC library's view extends itself under the keyboard, and SwiftUI offers
/// no modifier that stops a child from doing that.
struct SafeAreaFreeView<Content: View>: UIViewControllerRepresentable {
    @ViewBuilder let content: Content

    func makeUIViewController(context: Context) -> UIHostingController<SafeAreaFreeContent<Content>> {
        let controller = UIHostingController(rootView: root(context))
        controller.safeAreaRegions = []
        controller.view.backgroundColor = .clear
        return controller
    }

    func updateUIViewController(
        _ controller: UIHostingController<SafeAreaFreeContent<Content>>, context: Context
    ) {
        controller.rootView = root(context)
    }

    private func root(_ context: Context) -> SafeAreaFreeContent<Content> {
        SafeAreaFreeContent(scenePhase: context.environment.scenePhase, content: content)
    }
}

/// A hosting controller doesn't pass on the scene phase, which the library reads.
struct SafeAreaFreeContent<Content: View>: View {
    let scenePhase: ScenePhase
    let content: Content

    var body: some View {
        content.environment(\.scenePhase, scenePhase)
    }
}
