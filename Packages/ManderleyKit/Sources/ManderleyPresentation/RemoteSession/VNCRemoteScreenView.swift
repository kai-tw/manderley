import SwiftUI
import rootshellVNC

/// The remote picture and its input. This is the only file in this layer that
/// may use the VNC library, and it must never connect or disconnect the session.
public struct VNCRemoteScreenView: View {
    private let session: VNCSession
    private let pointerMode: PointerMode

    /// The library's view takes a new pointer mode only through this object.
    @State private var controls = VNCDesktopControls()

    public init(session: VNCSession, pointerMode: PointerMode) {
        self.session = session
        self.pointerMode = pointerMode
    }

    public var body: some View {
        // The library's own menu offers features that this app leaves out.
        RemoteDesktopView(
            session: session,
            initialPointerMode: RemotePointerMode(pointerMode),
            hostOwnsRecoveryChrome: true
        )
        .hidesHUD(true)
        .desktopControls(controls)
        .onChange(of: pointerMode) { _, mode in
            controls.setPointerMode(RemotePointerMode(mode))
        }
    }
}

private extension RemotePointerMode {
    init(_ mode: PointerMode) {
        switch mode {
        case .trackpad: self = .trackpad
        case .direct: self = .direct
        }
    }
}
