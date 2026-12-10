import Foundation
import SwiftData

enum GrowStatus: String, Codable {
    case preparing
    case growing
    case harvested
    case stopped
}

/// One grow, from preparing to harvest or stop. A regrow is a new batch linked to its parent (B9).
@Model
final class GrowBatch {
    var planID: String
    /// Set by "Mulai Fase Semai". Nil while preparing.
    var dayZero: Date?
    var status: GrowStatus
    var regrowCount: Int
    /// The batch this one regrows from. Nil for a first batch.
    var previous: GrowBatch?

    @Relationship(inverse: \GrowBatch.previous) var regrows: [GrowBatch] = []
    @Relationship(deleteRule: .cascade, inverse: \TaskCheck.batch) var taskChecks: [TaskCheck] = []
    @Relationship(deleteRule: .cascade, inverse: \PPMReading.batch) var ppmReadings: [PPMReading] = []
    @Relationship(deleteRule: .cascade, inverse: \HarvestCard.batch) var harvestCards: [HarvestCard] = []
    @Relationship(deleteRule: .cascade, inverse: \SproutCheck.batch) var sproutChecks: [SproutCheck] = []
    @Relationship(deleteRule: .cascade, inverse: \ProblemCheck.batch) var problemChecks: [ProblemCheck] = []

    init(planID: String,
         dayZero: Date? = nil,
         status: GrowStatus = .preparing,
         regrowCount: Int = 0,
         previous: GrowBatch? = nil) {
        self.planID = planID
        self.dayZero = dayZero
        self.status = status
        self.regrowCount = regrowCount
        self.previous = previous
    }
}
