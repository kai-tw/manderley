public struct DeleteMacUseCase: Sendable {
    private let macs: any MacRepository
    private let passwords: any PasswordRepository

    public init(macs: any MacRepository, passwords: any PasswordRepository) {
        self.macs = macs
        self.passwords = passwords
    }

    public func callAsFunction(_ mac: SavedMac) async throws {
        try await macs.delete(mac.id)
        do {
            try await passwords.delete(for: mac.id)
        } catch {
            try await macs.save(mac)
            throw error
        }
    }
}
