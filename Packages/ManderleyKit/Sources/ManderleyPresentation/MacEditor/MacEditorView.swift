import ManderleyDomain
import SwiftUI

struct MacEditorView: View {
    @State var viewModel: MacEditorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(text: $viewModel.draft.name) { Text("Name (optional)", bundle: .module) }
                    TextField(text: $viewModel.draft.host) { Text("IP address or host name", bundle: .module) }
                        .keyboardType(.URL)
                        .plainInput()
                    LabeledContent {
                        TextField(value: $viewModel.draft.port, format: .number.grouping(.never)) {
                            Text("Port", bundle: .module)
                        }
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                    } label: {
                        Text("Port", bundle: .module)
                    }
                }
                Section {
                    TextField(text: $viewModel.draft.username) { Text("Mac user name", bundle: .module) }
                        .textContentType(.username)
                        .plainInput()
                    SecureField(text: $viewModel.password) {
                        viewModel.isNew
                            ? Text("Mac password", bundle: .module)
                            : Text("New password (leave empty to keep)", bundle: .module)
                    }
                    .textContentType(.password)
                } footer: {
                    Text("Use the account you log in to this Mac with. The password stays in this device’s keychain.", bundle: .module)
                }
            }
            .navigationTitle(
                viewModel.isNew ? Text("Add Mac", bundle: .module) : Text("Edit Mac", bundle: .module)
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Text("Cancel", bundle: .module) }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { if await viewModel.save() { dismiss() } }
                    } label: {
                        Text("Save", bundle: .module)
                    }
                    .disabled(!viewModel.canSave)
                }
            }
        }
        .errorAlert($viewModel.errorMessage)
    }
}

private extension View {
    func plainInput() -> some View {
        textInputAutocapitalization(.never).autocorrectionDisabled()
    }
}
