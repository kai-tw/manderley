enum ModifierKey: CaseIterable, Sendable {
    case control, option, shift, command
}

/// The modifier keys that the key bar holds down.
struct ModifierKeys: Equatable, Sendable {
    enum State: Sendable {
        case off
        /// Applies to the next key or click, then turns off.
        case once
        /// Stays on until it is tapped again.
        case locked
    }

    private var states: [ModifierKey: State] = [:]

    subscript(key: ModifierKey) -> State { states[key] ?? .off }

    var held: Set<ModifierKey> { Set(states.filter { $0.value != .off }.keys) }

    mutating func tap(_ key: ModifierKey) {
        states[key] =
            switch self[key] {
            case .off: .once
            case .once: .locked
            case .locked: .off
            }
    }

    mutating func consume() {
        states = states.filter { $0.value == .locked }
    }
}
