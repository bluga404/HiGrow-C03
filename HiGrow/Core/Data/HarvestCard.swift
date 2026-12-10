import Foundation
import SwiftData

/// The small win at harvest: date, days taken and a photo.
@Model
final class HarvestCard {
    var at: Date
    var daysTaken: Int
    @Attribute(.externalStorage) var photo: Data?
    var batch: GrowBatch?

    init(at: Date, daysTaken: Int, photo: Data? = nil, batch: GrowBatch? = nil) {
        self.at = at
        self.daysTaken = daysTaken
        self.photo = photo
        self.batch = batch
    }
}
