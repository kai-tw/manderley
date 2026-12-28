import SwiftUI
import rootshellVNC

/// The remote picture, its input and the shared clipboard. This is the only file
/// in this layer that may use the VNC library, and it must never connect or
/// disconnect the session.
public struct VNCRemoteScreenView: View {
    private let session: VNCSession
    private let viewModel: RemoteSessionViewModel

    /// The library's view takes a new pointer mode only through this object.
    @State private var controls = VNCDesktopControls()
    @State private var keyboard: RemoteKeyboard
    @State private var clipboard: VNCClipboardSynchronizer?
    @Environment(\.scenePhase) private var scenePhase

    public init(session: VNCSession, viewModel: RemoteSessionViewModel) {
        self.session = session
        self.viewModel = viewModel
        _keyboard = State(initialValue: RemoteKeyboard(session: session))
    }

    public var body: some View {
        // The library's own menu offers features that this app leaves out.
        RemoteDesktopView(
            session: session,
            keyboardCapture: keyboard.capture,
            // These edges place the text that an input method is composing. The
            // picture already lies inside the safe area and above the keyboard,
            // so keeping clear of any edge again would push that text off it.
            hudSafeAreaEdges: [],
            initialPointerMode: RemotePointerMode(viewModel.pointerMode),
            hostOwnsRecoveryChrome: true
        )
        .hidesHUD(true)
        .desktopControls(controls)
        .onChange(of: viewModel.pointerMode) { _, mode in
            controls.setPointerMode(RemotePointerMode(mode))
        }
        .onChange(of: viewModel.isKeyboardShown, initial: true) { _, isShown in
            keyboard.setShown(isShown)
        }
        // The user can also hide the keyboard with its own key.
        .onChange(of: keyboard.capture.softwareKeyboardRequested) { _, isShown in
            keyboard.setShown(isShown)
            viewModel.isKeyboardShown = isShown
        }
        .onReceive(
            NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)
        ) { _ in
            keyboard.didAppear()
        }
        .onChange(of: scenePhase) { old, _ in
            if old == .active { viewModel.clipboard.markSeen(UIPasteboard.general.changeCount) }
        }
        .onAppear(perform: startClipboard)
        .onDisappear(perform: stopClipboard)
    }

    /// The picture appears only after the encryption check, so nothing on the
    /// clipboard leaves the device before that.
    private func startClipboard() {
        guard clipboard == nil else { return }
        let clipboard = VNCClipboardSynchronizer(session: session)
        clipboard.sharedClipboardEnabled = true
        clipboard.onTransfer = { [viewModel] direction, _ in
            if case .remoteToDevice = direction {
                viewModel.clipboard.markSeen(UIPasteboard.general.changeCount)
            }
        }
        if viewModel.clipboard.hasUnseenChange(UIPasteboard.general.changeCount) {
            clipboard.sendClipboard()
        }
        keyboard.bar.onSendClipboard = { [weak clipboard] in clipboard?.sendClipboard() }
        self.clipboard = clipboard
    }

    private func stopClipboard() {
        clipboard?.invalidate()
        clipboard = nil
    }
}

/// Joins the library's keyboard capture to the key bar.
@MainActor
private final class RemoteKeyboard {
    let capture = VNCKeyboardCapture()
    let bar = KeyBarViewModel()

    private lazy var accessory = KeyBarInputView(viewModel: bar)
    private var needsLayout = false

    init(session: VNCSession) {
        let keys = KeyboardInputHandler(
            sendKeyEvent: { session.sendKeyEvent(downFlag: $0, key: $1) },
            usesAppleModifierConvention: { session.serverUsesAppleModifierConvention })
        bar.onModifiersChange = { [capture] modifiers in
            capture.supplementalModifiers = VNCKeyboardModifiers(modifiers)
        }
        bar.onPress = { [capture] key, modifiers in
            capture.noteExternalInput()
            keys.handleKeysymTap(
                key.keysym, supplementalModifiers: VNCKeyboardModifiers(modifiers))
        }
        capture.onSupplementalModifiersConsumed = { [weak bar] in bar?.consumeModifiers() }
    }

    /// The library keeps the keyboard focus even while no keyboard shows, so an
    /// accessory left in place would stay on screen.
    func setShown(_ isShown: Bool) {
        if (capture.inputViews.accessory != nil) != isShown {
            capture.inputViews = VNCKeyboardInputViews(accessory: isShown ? accessory : nil)
            needsLayout = isShown
        }
        if capture.softwareKeyboardRequested != isShown {
            capture.softwareKeyboardRequested = isShown
        }
        if !isShown { bar.reset() }
    }

    /// As the keyboard slides in, UIKit first reports it too short by the height
    /// of the bottom safe area, which leaves the bar covering part of the
    /// picture. Loading the bar once more corrects that.
    func didAppear() {
        guard needsLayout else { return }
        needsLayout = false
        accessory.invalidateIntrinsicContentSize()
        capture.inputViews = VNCKeyboardInputViews(accessory: accessory)
    }
}

private extension SpecialKey {
    var keysym: UInt32 {
        switch self {
        case .escape: KeyboardInputHandler.keysymEscape
        case .tab: KeyboardInputHandler.keysymTab
        case .left: KeyboardInputHandler.keysymLeft
        case .up: KeyboardInputHandler.keysymUp
        case .down: KeyboardInputHandler.keysymDown
        case .right: KeyboardInputHandler.keysymRight
        }
    }
}

private extension VNCKeyboardModifiers {
    init(_ modifiers: ModifierKeys) {
        self = modifiers.held.reduce(into: []) { result, key in
            switch key {
            case .control: result.insert(.control)
            case .option: result.insert(.option)
            case .shift: result.insert(.shift)
            case .command: result.insert(.command)
            }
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
