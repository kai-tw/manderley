@MainActor
public protocol RemoteSessionService: AnyObject {
    /// The stream finishes after it delivers `.closed`.
    func connect(to mac: SavedMac, password: String) -> AsyncStream<LinkState>
    func disconnect(reason: EndReason)
}
