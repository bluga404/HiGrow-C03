import Foundation
import SwiftData

enum SproutResult: String, Codable {
    case sprouted
    case notYet
}

/// The answer to "Sudah muncul / Belum" after the 24h dark rest (B2).
@Model
final class SproutCheck {
    var at: Date
    var result: SproutResult
    var batch: GrowBatch?

    init(at: Date, result: SproutResult, batch: GrowBatch? = nil) {
        self.at = at
        self.result = result
        self.batch = batch
    }
}
