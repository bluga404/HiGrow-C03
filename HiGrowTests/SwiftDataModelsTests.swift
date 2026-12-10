import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct SwiftDataModelsTests {
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        return ModelContext(container)
    }

    @Test func saveAndFetchBatchWithChildren() throws {
        let context = try makeContext()
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        let batch = GrowBatch(planID: "kangkung", dayZero: now, status: .growing)
        context.insert(batch)
        context.insert(TaskCheck(taskID: "tumbuh.setup.mix", day: 8, doneAt: now, batch: batch))
        context.insert(PPMReading(ppm: 480, liters: 2, addedML: 1.5, at: now, batch: batch))
        context.insert(SproutCheck(at: now, result: .sprouted, batch: batch))
        context.insert(HarvestCard(at: now, daysTaken: 25, photo: Data([1, 2, 3]), batch: batch))
        try context.save()

        let batches = try context.fetch(FetchDescriptor<GrowBatch>())
        #expect(batches.count == 1)
        let fetched = try #require(batches.first)
        #expect(fetched.planID == "kangkung")
        #expect(fetched.status == .growing)
        #expect(fetched.regrowCount == 0)
        #expect(fetched.previous == nil)
        #expect(fetched.taskChecks.map(\.taskID) == ["tumbuh.setup.mix"])
        #expect(fetched.taskChecks.first?.day == 8)
        #expect(fetched.ppmReadings.first?.ppm == 480)
        #expect(fetched.ppmReadings.first?.addedML == 1.5)
        #expect(fetched.sproutChecks.first?.result == .sprouted)
        #expect(fetched.harvestCards.first?.daysTaken == 25)
        #expect(fetched.harvestCards.first?.photo == Data([1, 2, 3]))
    }

    @Test func newBatchStartsPreparingWithoutDayZero() throws {
        let context = try makeContext()
        context.insert(GrowBatch(planID: "kangkung"))
        try context.save()

        let fetched = try #require(try context.fetch(FetchDescriptor<GrowBatch>()).first)
        #expect(fetched.status == .preparing)
        #expect(fetched.dayZero == nil)
    }

    @Test func regrowBatchIsLinkedToItsParent() throws {
        let context = try makeContext()
        let parent = GrowBatch(planID: "kangkung", status: .harvested)
        let regrow = GrowBatch(planID: "kangkungRegrow", status: .growing, regrowCount: 1, previous: parent)
        context.insert(parent)
        context.insert(regrow)
        try context.save()

        let all = try context.fetch(FetchDescriptor<GrowBatch>())
        #expect(all.count == 2)
        let fetchedRegrow = try #require(all.first { $0.regrowCount == 1 })
        let fetchedParent = try #require(all.first { $0.regrowCount == 0 })
        #expect(fetchedRegrow.previous === fetchedParent)
        #expect(fetchedParent.regrows.count == 1)
        #expect(fetchedParent.regrows.first === fetchedRegrow)
    }

    @Test func deletingABatchDeletesItsChecks() throws {
        let context = try makeContext()
        let batch = GrowBatch(planID: "kangkung")
        context.insert(batch)
        context.insert(TaskCheck(taskID: "semai.setup.isi-air", day: 0, doneAt: .now, batch: batch))
        try context.save()

        context.delete(batch)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<TaskCheck>()).isEmpty)
    }

    @Test func toolItemsSaveOwnership() throws {
        let context = try makeContext()
        context.insert(ToolItem(toolID: "alat.setup.pinset", owned: true))
        context.insert(ToolItem(toolID: "alat.setup.tds"))
        try context.save()

        let tools = try context.fetch(FetchDescriptor<ToolItem>(sortBy: [SortDescriptor(\.toolID)]))
        #expect(tools.map(\.toolID) == ["alat.setup.pinset", "alat.setup.tds"])
        #expect(tools.map(\.owned) == [true, false])
    }
}
