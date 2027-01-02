import Testing

@testable import ManderleyPresentation

struct ClipboardTrackerTests {
    @Test func theFirstPictureKeepsTheMacsClipboard() {
        var tracker = ClipboardTracker()
        let changed = tracker.hasUnseenChange(7)
        #expect(!changed)
    }

    @Test func findsACopyMadeWhileThePictureWasGone() {
        var tracker = ClipboardTracker()
        _ = tracker.hasUnseenChange(7)
        tracker.markSeen(8)
        let first = tracker.hasUnseenChange(9)
        let second = tracker.hasUnseenChange(9)
        #expect(first)
        #expect(!second)
    }
}
