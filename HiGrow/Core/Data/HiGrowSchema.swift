import SwiftData

enum HiGrowSchema {
    static let models: [any PersistentModel.Type] = [
        GrowBatch.self,
        TaskCheck.self,
        PPMReading.self,
        HarvestCard.self,
        SproutCheck.self,
        ToolItem.self,
        ProblemCheck.self
    ]
}
