public enum SessionPhase: Equatable, Sendable {
    case connecting
    /// The only phase that may show the picture: the link is encrypted.
    case active
    case reconnecting(attempt: Int)
    case ended(EndReason)
}

public enum EndReason: Equatable, Sendable {
    case closedByUser
    case notEncrypted
    case loginRejected
    case passwordMissing
    case backgroundTimeout
    case failed(String)
}
