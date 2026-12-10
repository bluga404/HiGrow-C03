import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct TodayListTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let jan1 = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB

    private func list(day: Int, checks: Set<TaskCheckKey> = []) -> TodayList {
        let today = calendar.date(byAdding: .day, value: day, to: jan1)!
        let engine = DayEngine(plan: .kangkung, dayZero: jan1, today: today, calendar: calendar, checks: checks)
        return TodayList(engine: engine)
    }

    @Test func dayZeroShowsOpenSetupFirstAndNoMissed() {
        let result = list(day: 0)
        #expect(result.openSetup.map(\.id).contains("semai.setup.isi-air"))
        #expect(result.today.isEmpty)
        #expect(result.missed.isEmpty)
    }

    @Test func tickedSetupMovesFromOpenToToday() {
        let done: Set<TaskCheckKey> = [TaskCheckKey(taskID: "semai.setup.isi-air", day: 0)]
        let result = list(day: 0, checks: done)
        #expect(!result.openSetup.map(\.id).contains("semai.setup.isi-air"))
        #expect(result.today.map(\.id).contains("semai.setup.isi-air"))
    }

    @Test func untickedSetupStaysOnTopOnLaterDays() {
        let result = list(day: 3)
        #expect(result.openSetup.map(\.id).contains("semai.setup.isi-air"))
        #expect(result.today.map(\.id) == ["semai.daily.cek-rockwool"])
    }

    @Test func missedDailyShowsWithItsDay() {
        let result = list(day: 4)
        #expect(result.missed.map(\.id) == ["semai.daily.cek-rockwool"])
        #expect(result.missedDay == 3)
    }

    @Test func afterLastDayHasNothingToday() {
        let result = list(day: 30)
        #expect(result.today.isEmpty)
        #expect(result.missed.isEmpty)
    }

    @Test func ticksSurviveReopeningTheStore() throws {
        // A real file on disk: tick, drop the container, open it again.
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("test.store")

        do {
            let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: ModelConfiguration(url: url))
            let store = GrowStore(context: ModelContext(container), today: jan1, calendar: calendar)
            try store.startBatch()
            try store.setDayZero(jan1)
            try store.tick("semai.setup.isi-air")
        }

        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: ModelConfiguration(url: url))
        let reopened = GrowStore(context: ModelContext(container), today: jan1, calendar: calendar)
        #expect(reopened.dayNumber == 0)
        #expect(reopened.isDone("semai.setup.isi-air"))
        #expect(!reopened.openSetupTasks.map(\.id).contains("semai.setup.isi-air"))
    }
}
