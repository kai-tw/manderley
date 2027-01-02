import Observation

/// Keys that a Mac has and the on-screen keyboard lacks.
enum SpecialKey: CaseIterable, Sendable {
    case escape, tab, left, up, down, right
}

@MainActor @Observable
final class KeyBarViewModel {
    private(set) var modifiers = ModifierKeys()

    @ObservationIgnored var onModifiersChange: (ModifierKeys) -> Void = { _ in }
    @ObservationIgnored var onPress: (SpecialKey, ModifierKeys) -> Void = { _, _ in }
    @ObservationIgnored var onSendClipboard: () -> Void = {}

    func tap(_ key: ModifierKey) { update { $0.tap(key) } }

    /// Call after a key or click used the modifiers.
    func consumeModifiers() { update { $0.consume() } }

    func reset() { update { $0 = ModifierKeys() } }

    func press(_ key: SpecialKey) {
        onPress(key, modifiers)
        consumeModifiers()
    }

    func sendClipboard() { onSendClipboard() }

    private func update(_ change: (inout ModifierKeys) -> Void) {
        var changed = modifiers
        change(&changed)
        guard changed != modifiers else { return }
        modifiers = changed
        onModifiersChange(changed)
    }
}
