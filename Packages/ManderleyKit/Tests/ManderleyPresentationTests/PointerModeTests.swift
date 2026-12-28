import Testing
import UIKit

@testable import ManderleyPresentation

struct PointerModeTests {
    @Test func aPhoneStartsWithTheTrackpad() {
        #expect(PointerMode.standard(for: .phone) == .trackpad)
        #expect(PointerMode.standard(for: .pad) == .direct)
    }
}
