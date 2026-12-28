import ManderleyDomain
import Testing

@MainActor
struct ConnectToMacUseCaseTests {
    private let mac = SavedMac(host: "10.0.0.2", username: "sam")

    private func phases(
        _ session: FakeRemoteSessionService, _ passwords: FakePasswordRepository
    ) async -> [SessionPhase] {
        var phases: [SessionPhase] = []
        for await phase in ConnectToMacUseCase(passwords: passwords, session: session)(mac) {
            phases.append(phase)
        }
        return phases
    }

    @Test func showsAnEncryptedSession() async {
        let session = FakeRemoteSessionService(
            states: [.connected(isEncrypted: true), .closed(.failed("lost"))])
        let result = await phases(session, FakePasswordRepository([mac.id: "secret"]))
        #expect(result == [.connecting, .active, .ended(.failed("lost"))])
        #expect(session.receivedPasswords == ["secret"])
        #expect(session.disconnectReasons.isEmpty)
    }

    @Test func closesAnUnencryptedSessionWithoutShowingIt() async {
        let session = FakeRemoteSessionService(states: [.connected(isEncrypted: false)])
        let result = await phases(session, FakePasswordRepository([mac.id: "secret"]))
        #expect(result == [.connecting, .ended(.notEncrypted)])
        #expect(session.disconnectReasons == [.notEncrypted])
    }

    @Test func checksEncryptionAgainAfterReconnecting() async {
        let session = FakeRemoteSessionService(states: [
            .connected(isEncrypted: true), .reconnecting(attempt: 1), .connected(isEncrypted: false),
        ])
        let result = await phases(session, FakePasswordRepository([mac.id: "secret"]))
        #expect(result == [.connecting, .active, .reconnecting(attempt: 1), .ended(.notEncrypted)])
    }

    @Test(arguments: [
        (PasswordRepositoryError.cancelled, EndReason.closedByUser),
        (.notFound, .passwordMissing),
    ])
    func neverConnectsWithoutAPassword(error: PasswordRepositoryError, reason: EndReason) async {
        let session = FakeRemoteSessionService(states: [])
        let result = await phases(session, FakePasswordRepository(readError: error))
        #expect(result == [.connecting, .ended(reason)])
        #expect(session.receivedPasswords.isEmpty)
    }

    @Test(.timeLimit(.minutes(1)))
    func closesTheConnectionWhenItsConsumerIsCancelled() async {
        let session = FakeRemoteSessionService(states: [.connected(isEncrypted: true)])
        let connect = ConnectToMacUseCase(
            passwords: FakePasswordRepository([mac.id: "secret"]), session: session)
        let (active, signal) = AsyncStream.makeStream(of: Void.self)
        let consumer = Task {
            for await phase in connect(mac) where phase == .active { signal.yield() }
        }
        var iterator = active.makeAsyncIterator()
        await iterator.next()
        consumer.cancel()
        while session.disconnectReasons.isEmpty { await Task.yield() }
        #expect(session.disconnectReasons == [.closedByUser])
    }
}
