import ManderleyDomain
import Observation

@MainActor @Observable
public final class MacListViewModel {
    public private(set) var macs: [SavedMac] = []
    var errorMessage: String?

    private let repository: any MacRepository
    private let deleteMac: DeleteMacUseCase

    public init(repository: any MacRepository, deleteMac: DeleteMacUseCase) {
        self.repository = repository
        self.deleteMac = deleteMac
    }

    public func load() async {
        do {
            macs = try await repository.all()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func delete(_ mac: SavedMac) async {
        do {
            try await deleteMac(mac)
        } catch {
            errorMessage = ErrorText.message(for: error)
        }
        await load()
    }
}
