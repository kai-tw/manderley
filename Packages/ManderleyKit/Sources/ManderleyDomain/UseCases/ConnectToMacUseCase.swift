/// Reads the password, connects, and closes any link that is not encrypted.
@MainActor
public struct ConnectToMacUseCase {
    private let passwords: any PasswordRepository
    private let session: any RemoteSessionService

    public init(passwords: any PasswordRepository, session: any RemoteSessionService) {
        self.passwords = passwords
        self.session = session
    }

    /// The stream finishes after it delivers `.ended`. Cancelling its consumer
    /// closes the connection.
    public func callAsFunction(_ mac: SavedMac) -> AsyncStream<SessionPhase> {
        let (stream, continuation) = AsyncStream.makeStream(of: SessionPhase.self)
        let task = Task { @MainActor in
            defer { continuation.finish() }
            continuation.yield(.connecting)

            let password: String
            do {
                password = try await passwords.password(for: mac.id)
            } catch {
                continuation.yield(.ended(Self.reason(for: error)))
                return
            }
            guard !Task.isCancelled else { return }

            for await state in session.connect(to: mac, password: password) {
                let phase = SessionPolicy.phase(for: state)
                if phase == .ended(.notEncrypted) {
                    session.disconnect(reason: .notEncrypted)
                }
                continuation.yield(phase)
                if case .ended = phase { return }
            }
            session.disconnect(reason: .closedByUser)
        }
        continuation.onTermination = { termination in
            if case .cancelled = termination { task.cancel() }
        }
        return stream
    }

    private static func reason(for error: any Error) -> EndReason {
        switch error {
        case PasswordRepositoryError.cancelled: .closedByUser
        case PasswordRepositoryError.notFound: .passwordMissing
        default: .failed(error.localizedDescription)
        }
    }
}
