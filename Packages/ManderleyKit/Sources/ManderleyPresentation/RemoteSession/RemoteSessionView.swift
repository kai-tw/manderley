import ManderleyDomain
import SwiftUI

struct RemoteSessionView<RemoteScreen: View>: View {
    @State var viewModel: RemoteSessionViewModel
    let remoteScreen: (RemoteSessionViewModel) -> RemoteScreen

    @State private var attempt = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(
                    Text(verbatim: viewModel.mac.name.isEmpty ? viewModel.mac.host : viewModel.mac.name)
                )
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            viewModel.disconnect()
                            dismiss()
                        } label: {
                            Text("Close", bundle: .module)
                        }
                    }
                    if viewModel.phase == .active {
                        ToolbarItemGroup(placement: .primaryAction) {
                            Label { Text("Encrypted", bundle: .module) } icon: { Image(systemName: "lock.fill") }
                            pointerMenu
                            keyboardButton
                        }
                    }
                }
        }
        // Closing the screen cancels the task, which also closes the connection.
        .task(id: attempt) { await viewModel.connect() }
        .onChange(of: viewModel.phase) { _, phase in
            if phase == .ended(.closedByUser) { dismiss() }
        }
    }

    private var keyboardButton: some View {
        Button {
            viewModel.isKeyboardShown.toggle()
        } label: {
            if viewModel.isKeyboardShown {
                Label {
                    Text("Hide Keyboard", bundle: .module)
                } icon: {
                    Image(systemName: "keyboard.chevron.compact.down")
                }
            } else {
                Label { Text("Show Keyboard", bundle: .module) } icon: { Image(systemName: "keyboard") }
            }
        }
    }

    private var pointerMenu: some View {
        Menu {
            Picker(selection: $viewModel.pointerMode) {
                ForEach(PointerMode.allCases, id: \.self) { mode in
                    Label { mode.title } icon: { Image(systemName: mode.symbol) }
                        .tag(mode)
                }
            } label: {
                Text("Pointer", bundle: .module)
            }
        } label: {
            Label {
                Text("Pointer", bundle: .module)
            } icon: {
                Image(systemName: viewModel.pointerMode.symbol)
            }
        }
    }

    @ViewBuilder private var content: some View {
        switch viewModel.phase {
        case .active:
            remoteScreen(viewModel)
        case .connecting:
            ProgressView { Text("Connecting…", bundle: .module) }
        case .reconnecting(let attempt):
            ProgressView { Text("Reconnecting, attempt \(attempt)…", bundle: .module) }
        case .ended(let reason):
            ContentUnavailableView {
                Label {
                    Text("Disconnected", bundle: .module)
                } icon: {
                    Image(systemName: "xmark.circle")
                }
            } description: {
                Text(verbatim: ErrorText.message(for: reason))
            } actions: {
                Button { attempt += 1 } label: { Text("Try Again", bundle: .module) }
                    .buttonStyle(.borderedProminent)
            }
        }
    }
}

private extension PointerMode {
    var title: Text {
        switch self {
        case .trackpad: Text("Trackpad", bundle: .module)
        case .direct: Text("Direct Touch", bundle: .module)
        }
    }

    var symbol: String {
        switch self {
        case .trackpad: "rectangle.and.hand.point.up.left"
        case .direct: "hand.point.up.left"
        }
    }
}
