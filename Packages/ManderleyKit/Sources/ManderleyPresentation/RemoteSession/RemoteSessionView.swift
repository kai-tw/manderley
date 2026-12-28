import ManderleyDomain
import SwiftUI

struct RemoteSessionView<RemoteScreen: View>: View {
    @State var viewModel: RemoteSessionViewModel
    let remoteScreen: () -> RemoteScreen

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
                        ToolbarItem(placement: .primaryAction) {
                            Label { Text("Encrypted", bundle: .module) } icon: { Image(systemName: "lock.fill") }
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

    @ViewBuilder private var content: some View {
        switch viewModel.phase {
        case .active:
            remoteScreen()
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
