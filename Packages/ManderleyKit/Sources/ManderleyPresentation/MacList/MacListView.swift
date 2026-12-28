import ManderleyDomain
import SwiftUI

/// The first screen. The app target supplies the view models and the remote
/// screen, so this layer never builds anything from the data layer.
public struct MacListView<RemoteScreen: View>: View {
    @State private var viewModel: MacListViewModel
    @State private var editor: MacEditorViewModel?
    @State private var session: RemoteSessionViewModel?

    private let makeEditor: (SavedMac?) -> MacEditorViewModel
    private let makeSession: (SavedMac) -> RemoteSessionViewModel
    private let remoteScreen: (RemoteSessionViewModel) -> RemoteScreen

    public init(
        viewModel: MacListViewModel,
        makeEditor: @escaping (SavedMac?) -> MacEditorViewModel,
        makeSession: @escaping (SavedMac) -> RemoteSessionViewModel,
        @ViewBuilder remoteScreen: @escaping (RemoteSessionViewModel) -> RemoteScreen
    ) {
        _viewModel = State(initialValue: viewModel)
        self.makeEditor = makeEditor
        self.makeSession = makeSession
        self.remoteScreen = remoteScreen
    }

    public var body: some View {
        NavigationStack {
            List(viewModel.macs) { mac in
                Button {
                    session = makeSession(mac)
                } label: {
                    VStack(alignment: .leading) {
                        Text(verbatim: mac.name.isEmpty ? mac.host : mac.name)
                            .foregroundStyle(.primary)
                        Text(verbatim: "\(mac.username) · \(mac.host)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .swipeActions {
                    Button(role: .destructive) {
                        Task { await viewModel.delete(mac) }
                    } label: {
                        Label { Text("Delete", bundle: .module) } icon: { Image(systemName: "trash") }
                    }
                    Button {
                        editor = makeEditor(mac)
                    } label: {
                        Label { Text("Edit", bundle: .module) } icon: { Image(systemName: "pencil") }
                    }
                }
            }
            .overlay {
                if viewModel.macs.isEmpty {
                    ContentUnavailableView {
                        Label {
                            Text("No Macs Yet", bundle: .module)
                        } icon: {
                            Image(systemName: "desktopcomputer")
                        }
                    } description: {
                        Text("On your Mac, turn on Screen Sharing in System Settings, under General and then Sharing. Then add the Mac here.", bundle: .module)
                    }
                }
            }
            .navigationTitle(Text(verbatim: "Manderley"))
            .toolbar {
                Button {
                    editor = makeEditor(nil)
                } label: {
                    Label { Text("Add Mac", bundle: .module) } icon: { Image(systemName: "plus") }
                }
            }
        }
        .task { await viewModel.load() }
        .sheet(item: $editor, onDismiss: { Task { await viewModel.load() } }) {
            MacEditorView(viewModel: $0)
        }
        .fullScreenCover(item: $session) {
            RemoteSessionView(viewModel: $0, remoteScreen: remoteScreen)
        }
        .errorAlert($viewModel.errorMessage)
    }
}
