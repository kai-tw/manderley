import Testing

@testable import ManderleyPresentation

@MainActor
struct KeyBarViewModelTests {
    @Test func aTappedModifierAppliesToOneKey() {
        let bar = KeyBarViewModel()
        var sent: [Set<ModifierKey>] = []
        bar.onPress = { _, modifiers in sent.append(modifiers.held) }
        bar.tap(.command)
        bar.tap(.shift)
        bar.press(.left)
        bar.press(.left)
        #expect(sent == [[.command, .shift], []])
    }

    @Test func aSecondTapLocksAndAThirdReleases() {
        let bar = KeyBarViewModel()
        bar.tap(.shift)
        bar.tap(.shift)
        bar.press(.right)
        #expect(bar.modifiers[.shift] == .locked)
        bar.tap(.shift)
        #expect(bar.modifiers.held.isEmpty)
    }

    @Test func reportsEveryChangeToTheHeldModifiers() {
        let bar = KeyBarViewModel()
        var reported: [Set<ModifierKey>] = []
        bar.onModifiersChange = { reported.append($0.held) }
        bar.tap(.option)
        bar.consumeModifiers()
        bar.consumeModifiers()
        #expect(reported == [[.option], []])
    }
}
