/// What the connection reports, free of any VNC library type.
public enum LinkState: Equatable, Sendable {
    case connecting
    case connected(isEncrypted: Bool)
    case reconnecting(attempt: Int)
    case closed(EndReason)
}
