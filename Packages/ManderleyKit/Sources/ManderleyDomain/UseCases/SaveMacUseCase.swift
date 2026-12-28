/// Keeps the list and the keychain consistent. The list changes first, because
/// undoing it needs no Face ID, while restoring a password would.
public struct SaveMacUseCase: Sendable {
    private let macs: any MacRepository
    private let passwords: any PasswordRepository

    public init(macs: any MacRepository, passwords: any PasswordRepository) {
        self.macs = macs
        self.passwords = passwords
    }

    /// A `nil` password keeps the stored one.
    public func callAsFunction(_ mac: SavedMac, password: String?) async throws {
        let previous = try await macs.all().first { $0.id == mac.id }
        try await macs.save(mac)
        guard let password else { return }
        do {
            try await passwords.save(password, for: mac.id)
        } catch {
            if let previous {
                try await macs.save(previous)
            } else {
                try await macs.delete(mac.id)
            }
            throw error
        }
    }
}
