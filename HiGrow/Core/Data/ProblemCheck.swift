import Foundation
import SwiftData

/// One time the user picked a sign in "Ada masalah?". Used to show the next likely cause
/// when the same sign comes back on a later day.
@Model
final class ProblemCheck {
    /// `ProblemSign.rawValue`.
    var sign: String
    /// The grow day, or nil before Day 0.
    var day: Int?
    var at: Date
    var batch: GrowBatch?

    init(sign: ProblemSign, day: Int?, at: Date, batch: GrowBatch? = nil) {
        self.sign = sign.rawValue
        self.day = day
        self.at = at
        self.batch = batch
    }
}
