import Foundation
import CryptoKit

protocol CardDisplayItem {
    var desc: String { get }
    var isChecked: Bool { get set }
}

struct checklistTodo: CardDisplayItem, Identifiable {
    let id: UUID
    let imageName: String?
    let title: String?
    let desc: String
    var isChecked: Bool = false

    init(imageName: String? = nil, title: String? = nil, desc: String, isChecked: Bool = false) {
        self.id = Self.stableUUID(from: desc)
        self.imageName = imageName
        self.title = title
        self.desc = desc
        self.isChecked = isChecked
    }

    private static func stableUUID(from string: String) -> UUID {
        let hash = SHA256.hash(data: Data(string.utf8))
        let bytes = Array(hash.prefix(16))
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}
