import ManderleyDomain
import Observation

@MainActor @Observable
public final class RemoteSessionViewModel: Identifiable {
    public let mac: SavedMac
    public private(set) var phase: SessionPhase = .connecting

    private let connectToMac: ConnectToMacUseCase
    private let session: any RemoteSessionService

    public init(
        mac: SavedMac, connectToMac: ConnectToMacUseCase, session: any RemoteSessionService
    ) {
        self.mac = mac
        self.connectToMac = connectToMac
        self.session = session
    }

    /// Returns when the session has ended.
    public func connect() async {
        for await phase in connectToMac(mac) {
            self.phase = phase
        }
    }

    public func disconnect() {
        session.disconnect(reason: .closedByUser)
    }
}
