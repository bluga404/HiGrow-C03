import Foundation
import SwiftData

/// One tick of a plan task on a given day.
@Model
final class TaskCheck {
    var taskID: String
    var day: Int
    var doneAt: Date
    var batch: GrowBatch?

    init(taskID: String, day: Int, doneAt: Date, batch: GrowBatch? = nil) {
        self.taskID = taskID
        self.day = day
        self.doneAt = doneAt
        self.batch = batch
    }
}
