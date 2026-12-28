import Foundation
import ManderleyData
import ManderleyDomain
import Testing

struct FileMacRepositoryTests {
    private let fileURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)
        .appendingPathComponent("macs.json")

    @Test func startsEmpty() async throws {
        #expect(try await FileMacRepository(fileURL: fileURL).all().isEmpty)
    }

    @Test func keepsChangesAcrossLaunches() async throws {
        defer { try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent()) }
        var first = SavedMac(name: "書房", host: "10.0.0.2", username: "sam")
        let second = SavedMac(name: "Office", host: "office.local", port: 5901, username: "sam")
        let repository = FileMacRepository(fileURL: fileURL)
        try await repository.save(first)
        try await repository.save(second)
        first.name = "客廳"
        try await repository.save(first)
        #expect(try await FileMacRepository(fileURL: fileURL).all() == [first, second])

        try await repository.delete(first.id)
        #expect(try await FileMacRepository(fileURL: fileURL).all() == [second])
    }
}
