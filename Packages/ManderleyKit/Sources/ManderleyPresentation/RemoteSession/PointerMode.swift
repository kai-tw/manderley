import UIKit

/// What one finger does on the remote picture.
public enum PointerMode: CaseIterable, Sendable {
    /// The finger moves a visible cursor, as on a trackpad.
    case trackpad
    /// The finger clicks what it touches.
    case direct

    /// On a phone the finger hides what it tries to hit, so it moves a cursor instead.
    public static func standard(for idiom: UIUserInterfaceIdiom) -> PointerMode {
        idiom == .phone ? .trackpad : .direct
    }
}
