import ManderleyDomain
import Observation

@MainActor @Observable
public final class RemoteSessionViewModel: Identifiable {
    public let mac: SavedMac
    public private(set) var phase: SessionPhase = .connecting
    public var pointerMode: PointerMode
    public var isKeyboardShown = false

    /// Outlives the picture, which goes away during a reconnect.
    @ObservationIgnored var clipboard = ClipboardTracker()

    private let connectToMac: ConnectToMacUseCase
    private let session: any RemoteSessionService

    public init(
        mac: SavedMac,
        pointerMode: PointerMode,
        connectToMac: ConnectToMacUseCase,
        session: any RemoteSessionService
    ) {
        self.mac = mac
        self.pointerMode = pointerMode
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
