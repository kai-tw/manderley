import Foundation
import LocalAuthentication
import ManderleyDomain
import Security

/// Stores each password on this device only, readable after Face ID, Touch ID
/// or the device passcode.
public struct KeychainPasswordRepository: PasswordRepository {
    private let service: String
    private let prompt: String

    /// - Parameter prompt: Shown by the system when it asks for verification.
    public init(service: String, prompt: String) {
        self.service = service
        self.prompt = prompt
    }

    public func save(_ password: String, for id: SavedMac.ID) async throws {
        guard let access = SecAccessControlCreateWithFlags(
            nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly, .userPresence, nil)
        else {
            throw PasswordRepositoryError.keychain(status: errSecParam)
        }
        // Updating a protected item asks for verification; replacing it does not.
        try await delete(for: id)

        var item = query(for: id)
        item[kSecAttrAccessControl as String] = access
        item[kSecValueData as String] = Data(password.utf8)
        let status = SecItemAdd(item as CFDictionary, nil)
        guard status == errSecSuccess else { throw Self.error(for: status) }
    }

    public func password(for id: SavedMac.ID) async throws -> String {
        // SecItemCopyMatching blocks while the system asks for verification.
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                continuation.resume(with: Result { try read(id) })
            }
        }
    }

    public func delete(for id: SavedMac.ID) async throws {
        let status = SecItemDelete(query(for: id) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw Self.error(for: status)
        }
    }

    private func read(_ id: SavedMac.ID) throws -> String {
        let context = LAContext()
        context.localizedReason = prompt

        var request = query(for: id)
        request[kSecReturnData as String] = true
        request[kSecUseAuthenticationContext as String] = context

        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        guard status == errSecSuccess else { throw Self.error(for: status) }
        guard let data = result as? Data, let password = String(data: data, encoding: .utf8) else {
            throw PasswordRepositoryError.keychain(status: errSecDecode)
        }
        return password
    }

    private func query(for id: SavedMac.ID) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: id.uuidString,
        ]
    }

    static func error(for status: OSStatus) -> PasswordRepositoryError {
        switch status {
        case errSecUserCanceled: .cancelled
        case errSecItemNotFound: .notFound
        case errSecNotAvailable: .devicePasscodeNotSet
        default: .keychain(status: status)
        }
    }
}
