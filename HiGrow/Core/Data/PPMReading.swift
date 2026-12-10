import Foundation
import SwiftData

/// A TDS reading and the nutrient the app told the user to add.
@Model
final class PPMReading {
    var ppm: Int
    var liters: Double
    var addedML: Double
    var at: Date
    var batch: GrowBatch?

    init(ppm: Int, liters: Double, addedML: Double, at: Date, batch: GrowBatch? = nil) {
        self.ppm = ppm
        self.liters = liters
        self.addedML = addedML
        self.at = at
        self.batch = batch
    }
}
