import ManderleyDomain
import RFBProtocol
import RFBTransport
import rootshellVNC

enum LinkStateMapper {
    /// Returns `nil` for library states that mean nothing to the app.
    static func linkState(
        for state: VNCConnectionState,
        encryption: VNCContentEncryption?,
        lastError: VNCProtocolError?
    ) -> LinkState? {
        switch state {
        case .idle, .disconnecting:
            nil
        case .connecting:
            .connecting
        case .connected:
            .connected(isEncrypted: isEncrypted(encryption))
        case .reconnecting(let attempt, _):
            .reconnecting(attempt: attempt)
        case .disconnected:
            .closed(reason(for: lastError, message: nil))
        case .failed(let message):
            .closed(reason(for: lastError, message: message))
        }
    }

    /// Anything not known to be encrypted counts as unencrypted.
    static func isEncrypted(_ encryption: VNCContentEncryption?) -> Bool {
        switch encryption {
        case .tlsX509, .appleComCryption: true
        case .some(.none), nil: false
        }
    }

    private static func reason(for error: VNCProtocolError?, message: String?) -> EndReason {
        if case .authenticationFailed = error { return .loginRejected }
        return .failed(message ?? error?.localizedDescription ?? "")
    }
}
