import SwiftUI
import rootshellVNC

/// The remote picture and its input. This is the only file in this layer that
/// may use the VNC library, and it must never connect or disconnect the session.
public struct VNCRemoteScreenView: View {
    private let session: VNCSession

    public init(session: VNCSession) {
        self.session = session
    }

    public var body: some View {
        // The library's own menu offers features that this app leaves out.
        RemoteDesktopView(session: session, hostOwnsRecoveryChrome: true)
            .hidesHUD(true)
    }
}
