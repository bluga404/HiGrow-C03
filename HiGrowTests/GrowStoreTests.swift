import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct GrowStoreTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()

    private func day(_ offset: Int, from start: Date) -> Date {
        calendar.date(byAdding: .day, value: offset, to: start)!
    }

    private let jan1 = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB

    private func makeStore(today: Date) throws -> GrowStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        return GrowStore(context: ModelContext(container), today: today, calendar: calendar)
    }

    @Test func startBatchCreatesPreparingBatchWithoutState() throws {
        let store = try makeStore(today: jan1)
        #expect(store.batch == nil)
        #expect(store.dayNumber == nil)
        #expect(store.todayTasks.isEmpty)

        let batch = try store.startBatch()
        #expect(batch.status == .preparing)
        #expect(batch.planID == "kangkung")
        #expect(store.batch === batch)
        #expect(store.dayNumber == nil)
    }

    @Test func settingDayZeroStartsGrowingAndGivesState() throws {
        let store = try makeStore(today: jan1)
        try store.startBatch()
        try store.setDayZero(jan1)

        #expect(store.batch?.status == .growing)
        #expect(store.dayNumber == 0)
        #expect(store.currentPhase?.id == "semai")
        #expect(store.todayTasks.map(\.id).contains("semai.setup.isi-air"))
        #expect(store.openSetupTasks.map(\.id).contains("semai.setup.isi-air"))
    }

    @Test func tickSavesATaskCheck() throws {
        let store = try makeStore(today: jan1)
        try store.startBatch()
        try store.setDayZero(jan1)

        try store.tick("semai.setup.isi-air")
        let checks = try store.context.fetch(FetchDescriptor<TaskCheck>())
        #expect(checks.count == 1)
        #expect(checks.first?.taskID == "semai.setup.isi-air")
        #expect(checks.first?.day == 0)
        #expect(checks.first?.doneAt == jan1)
        #expect(checks.first?.batch === store.batch)
        #expect(store.isDone("semai.setup.isi-air"))
        #expect(!store.openSetupTasks.map(\.id).contains("semai.setup.isi-air"))
    }

    @Test func tickingTwiceSavesOneCheck() throws {
        let store = try makeStore(today: jan1)
        try store.startBatch()
        try store.setDayZero(jan1)

        try store.tick("semai.setup.isi-air")
        try store.tick("semai.setup.isi-air")
        #expect(try store.context.fetch(FetchDescriptor<TaskCheck>()).count == 1)
    }

    @Test func untickRemovesTheTaskCheck() throws {
        let store = try makeStore(today: jan1)
        try store.startBatch()
        try store.setDayZero(jan1)

        try store.tick("semai.setup.isi-air")
        try store.untick("semai.setup.isi-air")
        #expect(try store.context.fetch(FetchDescriptor<TaskCheck>()).isEmpty)
        #expect(!store.isDone("semai.setup.isi-air"))
        #expect(store.openSetupTasks.map(\.id).contains("semai.setup.isi-air"))
    }

    @Test func dailyTickBelongsToOneDay() throws {
        let store = try makeStore(today: day(2, from: jan1))
        try store.startBatch()
        try store.setDayZero(jan1)

        try store.tick("semai.daily.cek-rockwool")
        #expect(store.isDone("semai.daily.cek-rockwool"))

        store.today = day(3, from: jan1)
        #expect(!store.isDone("semai.daily.cek-rockwool"))
        #expect(store.missedDailyTasks.isEmpty)

        store.today = day(4, from: jan1)
        #expect(store.missedDailyTasks.map(\.id) == ["semai.daily.cek-rockwool"])
    }

    @Test func editingDayZeroChangesTodaysTasks() throws {
        let today = day(8, from: jan1)
        let store = try makeStore(today: today)
        try store.startBatch()
        try store.setDayZero(jan1)
        #expect(store.dayNumber == 8)
        #expect(store.todayTasks.map(\.id).contains("tumbuh.setup.mix"))

        // "Saya mulai kemarin": Day 0 moves one day later, so today is day 7.
        try store.setDayZero(day(1, from: jan1))
        #expect(store.dayNumber == 7)
        #expect(store.currentPhase?.id == "semai")
        #expect(!store.todayTasks.map(\.id).contains("tumbuh.setup.mix"))
        #expect(store.todayTasks.map(\.id).contains("semai.setup.siapkan-nutrisi"))
        #expect(store.batch?.status == .growing)
    }

    @Test func regrowBatchIsLinkedAndCounted() throws {
        let store = try makeStore(today: jan1)
        let first = try store.startBatch()
        let regrow = try store.startBatch(planID: "kangkungRegrow", previous: first)
        #expect(regrow.previous === first)
        #expect(regrow.regrowCount == 1)
        #expect(store.batch === regrow)
    }

    @Test func storeLoadsTheActiveBatchOnInit() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let context = ModelContext(container)
        context.insert(GrowBatch(planID: "kangkung", dayZero: jan1, status: .growing))
        try context.save()

        let store = GrowStore(context: context, today: jan1, calendar: calendar)
        #expect(store.batch?.status == .growing)
        #expect(store.dayNumber == 0)
    }
}
