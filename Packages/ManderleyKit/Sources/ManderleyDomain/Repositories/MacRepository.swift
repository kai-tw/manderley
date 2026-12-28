public protocol MacRepository: Sendable {
    func all() async throws -> [SavedMac]
    /// Adds the Mac, or replaces the one with the same `id`.
    func save(_ mac: SavedMac) async throws
    func delete(_ id: SavedMac.ID) async throws
}
