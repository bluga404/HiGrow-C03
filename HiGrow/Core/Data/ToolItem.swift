import Foundation
import SwiftData

/// Which tools the user has. Per user, not per batch, so "Tanam baru" can skip the shopping list.
@Model
final class ToolItem {
    var toolID: String
    var owned: Bool

    init(toolID: String, owned: Bool = false) {
        self.toolID = toolID
        self.owned = owned
    }
}
