import ManderleyDomain

struct FakeError: Error, Equatable {}

actor FakeMacRepository: MacRepository {
    private(set) var macs: [SavedMac]
    init(_ macs: [SavedMac] = []) { self.macs = macs }

    func all() -> [SavedMac] { macs }
    func save(_ mac: SavedMac) {
        if let index = macs.firstIndex(where: { $0.id == mac.id }) {
            macs[index] = mac
        } else {
            macs.append(mac)
        }
    }
    func delete(_ id: SavedMac.ID) { macs.removeAll { $0.id == id } }
}

actor FakePasswordRepository: PasswordRepository {
    private(set) var passwords: [SavedMac.ID: String]
    private let writeError: FakeError?
    private let readError: PasswordRepositoryError?

    init(
        _ passwords: [SavedMac.ID: String] = [:],
        writeError: FakeError? = nil,
        readError: PasswordRepositoryError? = nil
    ) {
        self.passwords = passwords
        self.writeError = writeError
        self.readError = readError
    }

    func save(_ password: String, for id: SavedMac.ID) throws {
        if let writeError { throw writeError }
        passwords[id] = password
    }
    func password(for id: SavedMac.ID) throws -> String {
        if let readError { throw readError }
        guard let password = passwords[id] else { throw PasswordRepositoryError.notFound }
        return password
    }
    func delete(for id: SavedMac.ID) throws {
        if let writeError { throw writeError }
        passwords[id] = nil
    }
}

@MainActor
final class FakeRemoteSessionService: RemoteSessionService {
    private(set) var receivedPasswords: [String] = []
    private(set) var disconnectReasons: [EndReason] = []
    private var continuation: AsyncStream<LinkState>.Continuation?
    private let states: [LinkState]

    /// Delivers `states` and then stays open until `disconnect`.
    init(states: [LinkState]) { self.states = states }

    func connect(to mac: SavedMac, password: String) -> AsyncStream<LinkState> {
        receivedPasswords.append(password)
        let (stream, continuation) = AsyncStream.makeStream(of: LinkState.self)
        self.continuation = continuation
        states.forEach { continuation.yield($0) }
        return stream
    }

    func disconnect(reason: EndReason) {
        disconnectReasons.append(reason)
        continuation?.yield(.closed(reason))
        continuation?.finish()
    }
}
