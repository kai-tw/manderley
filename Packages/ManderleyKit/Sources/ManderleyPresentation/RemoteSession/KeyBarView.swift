import SwiftUI

/// The row of Mac keys above the on-screen keyboard.
struct KeyBarView: View {
    static let height: CGFloat = 48

    let viewModel: KeyBarViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                key(.escape)
                key(.tab)
                ForEach(ModifierKey.allCases, id: \.self, content: modifier)
                key(.left)
                key(.up)
                key(.down)
                key(.right)
                Button {
                    viewModel.sendClipboard()
                } label: {
                    KeyCap(isOn: false) { Image(systemName: "doc.on.clipboard") }
                }
                .accessibilityLabel(Text("Send Clipboard to Mac", bundle: .module))
            }
            .padding(.horizontal, 8)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .buttonStyle(.plain)
        .frame(height: Self.height)
        // Larger type would push keys off a narrow phone.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func key(_ key: SpecialKey) -> some View {
        Button {
            viewModel.press(key)
        } label: {
            KeyCap(isOn: false) { key.label }
        }
        .buttonRepeatBehavior(key.repeats ? .enabled : .disabled)
        .accessibilityLabel(key.name)
    }

    private func modifier(_ key: ModifierKey) -> some View {
        let state = viewModel.modifiers[key]
        return Button {
            viewModel.tap(key)
        } label: {
            KeyCap(isOn: state != .off) {
                Text(verbatim: key.symbol).underline(state == .locked)
            }
        }
        .accessibilityLabel(Text(verbatim: key.name))
        .accessibilityValue(state.name)
    }
}

private struct KeyCap<Content: View>: View {
    let isOn: Bool
    @ViewBuilder let content: Content

    var body: some View {
        content
            .font(.body)
            .frame(minWidth: 36, minHeight: 36)
            .foregroundStyle(isOn ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .background(
                isOn ? AnyShapeStyle(.tint) : AnyShapeStyle(.fill.secondary),
                in: .rect(cornerRadius: 8)
            )
            .contentShape(.rect)
    }
}

private extension SpecialKey {
    var repeats: Bool {
        switch self {
        case .escape, .tab: false
        case .left, .up, .down, .right: true
        }
    }

    @ViewBuilder var label: some View {
        switch self {
        case .escape: Text(verbatim: "esc").font(.footnote)
        case .tab: Text(verbatim: "tab").font(.footnote)
        case .left: Image(systemName: "arrow.left")
        case .up: Image(systemName: "arrow.up")
        case .down: Image(systemName: "arrow.down")
        case .right: Image(systemName: "arrow.right")
        }
    }

    var name: Text {
        switch self {
        case .escape: Text(verbatim: "Escape")
        case .tab: Text(verbatim: "Tab")
        case .left: Text("Left Arrow", bundle: .module)
        case .up: Text("Up Arrow", bundle: .module)
        case .down: Text("Down Arrow", bundle: .module)
        case .right: Text("Right Arrow", bundle: .module)
        }
    }
}

private extension ModifierKey {
    var symbol: String {
        switch self {
        case .control: "⌃"
        case .option: "⌥"
        case .shift: "⇧"
        case .command: "⌘"
        }
    }

    /// Apple keeps these names in English in Traditional Chinese too.
    var name: String {
        switch self {
        case .control: "Control"
        case .option: "Option"
        case .shift: "Shift"
        case .command: "Command"
        }
    }
}

private extension ModifierKeys.State {
    var name: Text {
        switch self {
        case .off: Text("Off", bundle: .module)
        case .once: Text("On for the next key", bundle: .module)
        case .locked: Text("Locked", bundle: .module)
        }
    }
}
