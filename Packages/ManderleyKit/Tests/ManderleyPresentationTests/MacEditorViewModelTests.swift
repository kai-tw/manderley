import ManderleyDomain
import Testing

@testable import ManderleyPresentation

private actor MemoryStore: MacRepository, PasswordRepository {
    var macs: [SavedMac] = []
    var passwords: [SavedMac.ID: String] = [:]

    func all() -> [SavedMac] { macs }
    func save(_ mac: SavedMac) { macs = macs.filter { $0.id != mac.id } + [mac] }
    func delete(_ id: SavedMac.ID) { macs.removeAll { $0.id == id } }
    func save(_ password: String, for id: SavedMac.ID) { passwords[id] = password }
    func password(for id: SavedMac.ID) -> String { passwords[id] ?? "" }
    func delete(for id: SavedMac.ID) { passwords[id] = nil }
}

@MainActor
struct MacEditorViewModelTests {
    private let store = MemoryStore()

    private func editor(_ mac: SavedMac?) -> MacEditorViewModel {
        MacEditorViewModel(mac: mac, saveMac: SaveMacUseCase(macs: store, passwords: store))
    }

    @Test func aNewMacNeedsAPassword() {
        let viewModel = editor(nil)
        viewModel.draft.host = "10.0.0.2"
        viewModel.draft.username = "sam"
        #expect(!viewModel.canSave)
        viewModel.password = "secret"
        #expect(viewModel.canSave)
    }

    @Test func savesTrimmedFieldsAndForgetsThePassword() async {
        let viewModel = editor(nil)
        viewModel.draft.host = " 10.0.0.2 "
        viewModel.draft.username = "sam "
        viewModel.password = " secret "
        #expect(await viewModel.save())
        #expect(await store.macs.first?.host == "10.0.0.2")
        #expect(await store.passwords[viewModel.draft.id] == " secret ")
        #expect(viewModel.password.isEmpty)
    }

    @Test func anExistingMacKeepsItsPassword() async {
        let mac = SavedMac(host: "10.0.0.2", username: "sam")
        await store.save("old", for: mac.id)
        #expect(await editor(mac).save())
        #expect(await store.passwords[mac.id] == "old")
    }
}
