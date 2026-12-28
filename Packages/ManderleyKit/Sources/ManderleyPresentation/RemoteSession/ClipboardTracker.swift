/// Finds text copied on this device while the remote picture was gone, such as
/// during a reconnect. Clipboard sharing starts fresh with each picture and
/// would skip it.
struct ClipboardTracker: Sendable {
    private var seen: Int?

    /// `changeCount` is the pasteboard's counter. Reading it never asks the
    /// user for permission to paste.
    mutating func markSeen(_ changeCount: Int) {
        seen = changeCount
    }

    /// Returns `false` for the first picture of a session, so connecting never
    /// replaces what is on the Mac's clipboard.
    mutating func hasUnseenChange(_ changeCount: Int) -> Bool {
        defer { seen = changeCount }
        return seen.map { $0 != changeCount } ?? false
    }
}
