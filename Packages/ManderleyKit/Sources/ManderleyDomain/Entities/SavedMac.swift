import Foundation

public struct SavedMac: Identifiable, Hashable, Sendable {
    public static let defaultPort: UInt16 = 5900

    public let id: UUID
    public var name: String
    /// An IP address or a host name.
    public var host: String
    public var port: UInt16
    public var username: String

    public init(
        id: UUID = UUID(),
        name: String = "",
        host: String = "",
        port: UInt16 = SavedMac.defaultPort,
        username: String = ""
    ) {
        self.id = id
        self.name = name
        self.host = host
        self.port = port
        self.username = username
    }
}
