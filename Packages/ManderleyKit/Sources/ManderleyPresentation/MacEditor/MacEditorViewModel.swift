import Foundation
import ManderleyDomain
import Observation

@MainActor @Observable
public final class MacEditorViewModel: Identifiable {
    public var draft: SavedMac
    public var password = ""
    public private(set) var isSaving = false
    var errorMessage: String?

    let isNew: Bool
    private let saveMac: SaveMacUseCase

    /// - Parameter mac: The Mac to edit, or `nil` to add one.
    public init(mac: SavedMac?, saveMac: SaveMacUseCase) {
        draft = mac ?? SavedMac()
        isNew = mac == nil
        self.saveMac = saveMac
    }

    public var canSave: Bool {
        !isSaving && draft.port != 0
            && !trimmed(draft.host).isEmpty
            && !trimmed(draft.username).isEmpty
            && !(isNew && password.isEmpty)
    }

    /// Returns whether the Mac was saved.
    public func save() async -> Bool {
        guard canSave else { return false }
        isSaving = true
        defer { isSaving = false }

        draft.name = trimmed(draft.name)
        draft.host = trimmed(draft.host)
        draft.username = trimmed(draft.username)
        do {
            try await saveMac(draft, password: password.isEmpty ? nil : password)
            password = ""
            return true
        } catch {
            errorMessage = ErrorText.message(for: error)
            return false
        }
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
