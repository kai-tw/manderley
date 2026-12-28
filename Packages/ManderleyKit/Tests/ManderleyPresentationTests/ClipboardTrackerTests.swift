import Testing

@testable import ManderleyPresentation

struct ClipboardTrackerTests {
    @Test func theFirstPictureKeepsTheMacsClipboard() {
        var tracker = ClipboardTracker()
        #expect(!tracker.hasUnseenChange(7))
    }

    @Test func findsACopyMadeWhileThePictureWasGone() {
        var tracker = ClipboardTracker()
        _ = tracker.hasUnseenChange(7)
        tracker.markSeen(8)
        #expect(tracker.hasUnseenChange(9))
        #expect(!tracker.hasUnseenChange(9))
    }
}
