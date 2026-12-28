import Foundation
import ManderleyDomain

struct SavedMacDTO: Codable, Equatable {
    var id: UUID
    var name: String
    var host: String
    var port: UInt16
    var username: String
}

extension SavedMacDTO {
    init(_ mac: SavedMac) {
        self.init(id: mac.id, name: mac.name, host: mac.host, port: mac.port, username: mac.username)
    }

    var entity: SavedMac {
        SavedMac(id: id, name: name, host: host, port: port, username: username)
    }
}
