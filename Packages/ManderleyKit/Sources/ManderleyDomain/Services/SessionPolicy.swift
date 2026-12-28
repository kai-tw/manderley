public enum SessionPolicy {
    public static func phase(for state: LinkState) -> SessionPhase {
        switch state {
        case .connecting: .connecting
        case .connected(isEncrypted: true): .active
        case .connected(isEncrypted: false): .ended(.notEncrypted)
        case .reconnecting(let attempt): .reconnecting(attempt: attempt)
        case .closed(let reason): .ended(reason)
        }
    }
}
