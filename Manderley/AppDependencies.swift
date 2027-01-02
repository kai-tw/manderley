import Foundation
import ManderleyData
import ManderleyDomain
import ManderleyPresentation
import UIKit
import rootshellVNC

/// The only place that joins the layers. It gives one `VNCSession` to the data
/// layer, which connects it, and to the presentation layer, which draws it.
@MainActor
final class AppDependencies {
    private let vncSession = VNCSession(configuration: VNCRemoteSessionService.configuration)
    private let macs: any MacRepository
    private let passwords: any PasswordRepository
    private let session: any RemoteSessionService

    init() {
        macs = FileMacRepository(
            fileURL: URL.applicationSupportDirectory.appending(path: "macs.json"))
        passwords = KeychainPasswordRepository(
            service: "net.kaiwu.manderley.mac-password",
            prompt: String(localized: "NSFaceIDUsageDescription", table: "InfoPlist"))
        session = VNCRemoteSessionService(session: vncSession)
    }

    func makeMacList() -> MacListViewModel {
        MacListViewModel(
            repository: macs, deleteMac: DeleteMacUseCase(macs: macs, passwords: passwords))
    }

    func makeEditor(for mac: SavedMac?) -> MacEditorViewModel {
        MacEditorViewModel(mac: mac, saveMac: SaveMacUseCase(macs: macs, passwords: passwords))
    }

    func makeSession(for mac: SavedMac) -> RemoteSessionViewModel {
        RemoteSessionViewModel(
            mac: mac,
            pointerMode: .standard(for: UIDevice.current.userInterfaceIdiom),
            connectToMac: ConnectToMacUseCase(passwords: passwords, session: session),
            session: session)
    }

    func makeRemoteScreen(for viewModel: RemoteSessionViewModel) -> VNCRemoteScreenView {
        VNCRemoteScreenView(session: vncSession, viewModel: viewModel)
    }
}
