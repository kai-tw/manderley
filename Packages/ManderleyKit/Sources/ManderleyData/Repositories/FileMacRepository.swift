import Foundation
import ManderleyDomain

public actor FileMacRepository: MacRepository {
    private let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func all() throws -> [SavedMac] {
        try read().map(\.entity)
    }

    public func save(_ mac: SavedMac) throws {
        var items = try read()
        let item = SavedMacDTO(mac)
        if let index = items.firstIndex(where: { $0.id == mac.id }) {
            items[index] = item
        } else {
            items.append(item)
        }
        try write(items)
    }

    public func delete(_ id: SavedMac.ID) throws {
        try write(read().filter { $0.id != id })
    }

    private func read() throws -> [SavedMacDTO] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        return try JSONDecoder().decode([SavedMacDTO].self, from: Data(contentsOf: fileURL))
    }

    private func write(_ items: [SavedMacDTO]) throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(items).write(to: fileURL, options: .atomic)
    }
}
