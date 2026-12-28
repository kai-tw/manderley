import ManderleyDomain
import RFBProtocol
import RFBTransport
import Testing
import rootshellVNC

@testable import ManderleyData

struct LinkStateMapperTests {
    private func map(
        _ state: VNCConnectionState, _ encryption: VNCContentEncryption? = nil,
        error: VNCProtocolError? = nil
    ) -> LinkState? {
        LinkStateMapper.linkState(for: state, encryption: encryption, lastError: error)
    }

    @Test func connectedReportsEncryption() {
        let apple = VNCContentEncryption.appleComCryption(
            cipherMode: nil, keyLength: 128, mediaSRTP: false)
        #expect(map(.connected, apple) == .connected(isEncrypted: true))
        #expect(map(.connected, VNCContentEncryption.none) == .connected(isEncrypted: false))
        #expect(map(.connected, nil) == .connected(isEncrypted: false))
    }

    @Test func rejectedLoginHasItsOwnReason() {
        #expect(
            map(.failed("no"), error: .authenticationFailed("no")) == .closed(.loginRejected))
        #expect(map(.failed("no route")) == .closed(.failed("no route")))
    }

    @Test @MainActor func onlySRPLoginIsAllowed() {
        let configuration = VNCRemoteSessionService.configuration
        #expect(configuration.securityPolicy == .macAuthentication)
        #expect(configuration.requiresSRPForMacAuthentication)
        #expect(configuration.videoQualityMode == .standard)
    }
}
