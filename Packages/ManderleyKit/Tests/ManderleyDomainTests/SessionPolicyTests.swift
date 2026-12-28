import ManderleyDomain
import Testing

struct SessionPolicyTests {
    @Test func onlyAnEncryptedLinkIsActive() {
        #expect(SessionPolicy.phase(for: .connected(isEncrypted: true)) == .active)
        #expect(SessionPolicy.phase(for: .connected(isEncrypted: false)) == .ended(.notEncrypted))
    }

    @Test func otherStatesPassThrough() {
        #expect(SessionPolicy.phase(for: .connecting) == .connecting)
        #expect(SessionPolicy.phase(for: .reconnecting(attempt: 3)) == .reconnecting(attempt: 3))
        #expect(SessionPolicy.phase(for: .closed(.loginRejected)) == .ended(.loginRejected))
    }
}
