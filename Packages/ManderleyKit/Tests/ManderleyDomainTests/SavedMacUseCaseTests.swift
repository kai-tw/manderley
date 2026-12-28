import ManderleyDomain
import Testing

struct SavedMacUseCaseTests {
    private let mac = SavedMac(name: "Studio", host: "10.0.0.2", username: "sam")

    @Test func savesTheMacAndItsPassword() async throws {
        let macs = FakeMacRepository(), passwords = FakePasswordRepository()
        try await SaveMacUseCase(macs: macs, passwords: passwords)(mac, password: "secret")
        #expect(await macs.macs == [mac])
        #expect(await passwords.passwords == [mac.id: "secret"])
    }

    @Test func keepsTheStoredPasswordWhenNoneIsGiven() async throws {
        let passwords = FakePasswordRepository([mac.id: "old"])
        var edited = mac
        edited.name = "Office"
        let macs = FakeMacRepository([mac])
        try await SaveMacUseCase(macs: macs, passwords: passwords)(edited, password: nil)
        #expect(await macs.macs == [edited])
        #expect(await passwords.passwords == [mac.id: "old"])
    }

    @Test func removesANewMacWhenItsPasswordCannotBeSaved() async {
        let macs = FakeMacRepository()
        let save = SaveMacUseCase(macs: macs, passwords: FakePasswordRepository(writeError: FakeError()))
        await #expect(throws: FakeError.self) { try await save(mac, password: "secret") }
        #expect(await macs.macs.isEmpty)
    }

    @Test func restoresAnEditedMacWhenItsPasswordCannotBeSaved() async {
        let macs = FakeMacRepository([mac])
        let save = SaveMacUseCase(macs: macs, passwords: FakePasswordRepository(writeError: FakeError()))
        let edited = SavedMac(id: mac.id, host: "10.0.0.9", username: "sam")
        await #expect(throws: FakeError.self) { try await save(edited, password: "secret") }
        #expect(await macs.macs == [mac])
    }

    @Test func deletesTheMacAndItsPassword() async throws {
        let macs = FakeMacRepository([mac]), passwords = FakePasswordRepository([mac.id: "secret"])
        try await DeleteMacUseCase(macs: macs, passwords: passwords)(mac)
        #expect(await macs.macs.isEmpty)
        #expect(await passwords.passwords.isEmpty)
    }

    @Test func restoresTheMacWhenItsPasswordCannotBeDeleted() async {
        let macs = FakeMacRepository([mac])
        let delete = DeleteMacUseCase(macs: macs, passwords: FakePasswordRepository(writeError: FakeError()))
        await #expect(throws: FakeError.self) { try await delete(mac) }
        #expect(await macs.macs == [mac])
    }
}
