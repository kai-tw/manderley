import ManderleyDomain
import Observation
import rootshellVNC

/// Owns connecting and disconnecting. The same `VNCSession` draws the picture in
/// the presentation layer, which must never connect or disconnect it.
@MainActor
public final class VNCRemoteSessionService: RemoteSessionService {
    /// SRP inside Apple's login type 33, as Apple's own client uses it. It never
    /// sends the password, and it proves that the server knows it. Every other
    /// login type is refused, and nothing falls back to type 33's plain mode,
    /// which would send the encrypted password to an unverified server.
    public static var configuration: VNCConfiguration {
        var configuration = VNCConfiguration(
            videoQualityMode: .standard,
            displaySizingMode: .remoteDisplay,
            displayMode: .oneDisplay,
            enableRemoteAudio: false,
            securityPolicy: .macAuthentication
        )
        configuration.requiresSRPForMacAuthentication = true
        return configuration
    }

    private let session: VNCSession
    private var attempt: Attempt?

    public init(session: VNCSession) {
        self.session = session
    }

    public func connect(to mac: SavedMac, password: String) -> AsyncStream<LinkState> {
        disconnect(reason: .closedByUser)

        let (stream, continuation) = AsyncStream.makeStream(of: LinkState.self)
        let attempt = Attempt(continuation: continuation)
        self.attempt = attempt
        session.configuration = Self.configuration

        let credentials = VNCCredentials(
            host: mac.host, port: mac.port, password: password, username: mac.username)
        Task {
            // Closed before the connection even started.
            guard self.attempt === attempt else { return }
            observe(attempt)
            do {
                try await session.connect(credentials: credentials)
            } catch {
                // The session publishes a failed attempt as a state change. Only a
                // refusal to start leaves the state alone.
                if !attempt.hasStarted {
                    finish(attempt, with: .failed(error.localizedDescription))
                }
            }
        }
        return stream
    }

    public func disconnect(reason: EndReason) {
        guard let attempt else { return }
        session.disconnect()
        finish(attempt, with: reason)
    }

    private func observe(_ attempt: Attempt) {
        guard self.attempt === attempt else { return }
        let state = withObservationTracking {
            // Read every input here, so a change to any of them is seen.
            LinkStateMapper.linkState(
                for: session.connectionState,
                encryption: session.negotiatedContentEncryption,
                lastError: session.lastError)
        } onChange: { [weak self] in
            // Runs before the new value is stored, so read it on the next turn.
            Task { @MainActor in self?.observe(attempt) }
        }
        report(state, for: attempt)
    }

    private func report(_ state: LinkState?, for attempt: Attempt) {
        guard let state else { return }
        // Until this attempt starts, the session still shows how the last one ended.
        if !attempt.hasStarted {
            guard session.connectionState == .connecting || session.connectionState == .connected
            else { return }
            attempt.hasStarted = true
        }
        guard state != attempt.lastReported else { return }
        attempt.lastReported = state
        if case .closed(let reason) = state {
            finish(attempt, with: reason)
        } else {
            attempt.continuation.yield(state)
        }
    }

    private func finish(_ attempt: Attempt, with reason: EndReason) {
        guard self.attempt === attempt else { return }
        self.attempt = nil
        attempt.continuation.yield(.closed(reason))
        attempt.continuation.finish()
    }

    @MainActor
    private final class Attempt {
        let continuation: AsyncStream<LinkState>.Continuation
        var hasStarted = false
        var lastReported: LinkState?

        init(continuation: AsyncStream<LinkState>.Continuation) {
            self.continuation = continuation
        }
    }
}
