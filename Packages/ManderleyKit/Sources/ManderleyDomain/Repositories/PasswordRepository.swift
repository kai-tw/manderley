public protocol PasswordRepository: Sendable {
    func save(_ password: String, for id: SavedMac.ID) async throws
    /// Asks the person to verify with Face ID, Touch ID or the device passcode.
    func password(for id: SavedMac.ID) async throws -> String
    /// Succeeds when there is nothing to delete.
    func delete(for id: SavedMac.ID) async throws
}

public enum PasswordRepositoryError: Error, Equatable, Sendable {
    case cancelled
    case notFound
    /// Passwords can only be stored on a device that has a passcode.
    case devicePasscodeNotSet
    case keychain(status: Int32)
}
