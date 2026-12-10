import Foundation
import Testing
@testable import HiGrow

@MainActor
struct DayEngineTests {
    let plan = GrowPlan.kangkung

    private func calendar(_ zone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone)!
        return calendar
    }

    private func date(_ string: String, _ zone: String = "Asia/Jakarta") -> Date {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: zone)!
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.date(from: string)!
    }

    /// Day 0 = 2026-01-01 at 07:30 WIB. `offset` days later at 06:00.
    private func engine(day offset: Int, checks: Set<TaskCheckKey> = []) -> DayEngine {
        let cal = calendar("Asia/Jakarta")
        let dayZero = date("2026-01-01 07:30")
        let base = cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: dayZero))!
        let today = cal.date(byAdding: .hour, value: 6, to: base)!
        return DayEngine(plan: plan, dayZero: dayZero, today: today, calendar: cal, checks: checks)
    }

    @Test func dayZero() {
        let e = engine(day: 0)
        #expect(e.dayNumber == 0)
        #expect(e.currentPhase?.id == "semai")
        #expect(e.todayTasks.map(\.id).contains("semai.setup.isi-air"))
        #expect(e.missedDailyTasks.isEmpty)
        #expect(e.daysToHarvest == 28)
        #expect(!e.isHarvestWindowOpen)
        #expect(!e.isPastLastDay)
    }

    @Test func midnightStartsANewDay() {
        let cal = calendar("Asia/Jakarta")
        let dayZero = date("2026-01-01 07:30")
        let before = DayEngine(plan: plan, dayZero: dayZero, today: date("2026-01-01 23:59"), calendar: cal)
        let after = DayEngine(plan: plan, dayZero: dayZero, today: date("2026-01-02 00:00"), calendar: cal)
        #expect(before.dayNumber == 0)
        #expect(after.dayNumber == 1)
    }

    @Test func daySevenToEightChangesPhase() {
        let seven = engine(day: 7)
        let eight = engine(day: 8)
        #expect(seven.currentPhase?.id == "semai")
        #expect(eight.currentPhase?.id == "tumbuh")
        #expect(eight.todayTasks.map(\.id).contains("tumbuh.setup.mix"))
        #expect(!eight.todayTasks.map(\.id).contains("semai.daily.cek-rockwool"))
    }

    @Test func dayTwentyOneOpensHarvestWindow() {
        #expect(!engine(day: 20).isHarvestWindowOpen)
        let e = engine(day: 21)
        #expect(e.isHarvestWindowOpen)
        #expect(e.currentPhase?.id == "rimbun")
        #expect(e.daysToHarvest == 7)
    }

    @Test func dayTwentyEightAndAfter() {
        let last = engine(day: 28)
        #expect(last.currentPhase?.id == "panen")
        #expect(last.daysToHarvest == 0)
        #expect(!last.isPastLastDay)
        #expect(last.isHarvestWindowOpen)

        let after = engine(day: 30)
        #expect(after.isPastLastDay)
        #expect(after.currentPhase?.id == "panen")
        #expect(after.daysToHarvest == 0)
        #expect(after.todayTasks.isEmpty)
    }

    @Test func missedDailyTaskShowsOneDayThenDrops() {
        let id = "semai.daily.cek-rockwool"
        // Day 3 not ticked: it shows as missed on day 4.
        #expect(engine(day: 4).missedDailyTasks.map(\.id) == [id])
        // Ticked on day 3: nothing missed on day 4.
        let ticked: Set<TaskCheckKey> = [TaskCheckKey(taskID: id, day: 3)]
        #expect(engine(day: 4, checks: ticked).missedDailyTasks.isEmpty)
        // Day 3 was missed but day 4 was done: on day 5 the day 3 miss has dropped off.
        let day4Done: Set<TaskCheckKey> = [TaskCheckKey(taskID: id, day: 4)]
        #expect(engine(day: 5, checks: day4Done).missedDailyTasks.isEmpty)
    }

    @Test func missedDayDoesNotPileUp() {
        // Nothing ticked for days 1 to 5. On day 6 only day 5 shows as missed.
        let e = engine(day: 6)
        #expect(e.missedDailyTasks.map(\.id) == ["semai.daily.cek-rockwool"])
    }

    @Test func setupTaskStaysUntilDone() {
        let id = "tumbuh.setup.mix"
        #expect(engine(day: 8).openSetupTasks.map(\.id).contains(id))
        #expect(engine(day: 12).openSetupTasks.map(\.id).contains(id))
        let done: Set<TaskCheckKey> = [TaskCheckKey(taskID: id, day: 10)]
        #expect(!engine(day: 12, checks: done).openSetupTasks.map(\.id).contains(id))
        #expect(!engine(day: 7).openSetupTasks.map(\.id).contains(id))
    }

    @Test func tasksBeforeDayZeroAreNotOpenSetupTasks() {
        let ids = engine(day: 0).openSetupTasks.map(\.id)
        #expect(!ids.contains { $0.hasPrefix("alat.") || $0.hasPrefix("benih.") })
    }

    @Test func timeZoneChangeMovesTheDayBoundary() {
        // Same instants, two calendars. 16:30 UTC on Jan 2 is 23:30 in WIB (UTC+7) but 00:30 on Jan 3 in WITA (UTC+8).
        let dayZero = date("2026-01-01 12:00")
        let today = date("2026-01-02 23:30")
        let wib = DayEngine(plan: plan, dayZero: dayZero, today: today, calendar: calendar("Asia/Jakarta"))
        let wita = DayEngine(plan: plan, dayZero: dayZero, today: today, calendar: calendar("Asia/Makassar"))
        #expect(wib.dayNumber == 1)
        #expect(wita.dayNumber == 2)
    }

    @Test func wibToWitaKeepsDayZeroDateWhenPhoneZoneChanges() {
        // Day 0 was set at 23:30 WIB on Jan 1 (00:30 Jan 2 in WITA).
        // The user flies to WITA. Day 0 now starts on Jan 2 in the new zone.
        let dayZero = date("2026-01-01 23:30")
        let wita = calendar("Asia/Makassar")
        let jan2Morning = date("2026-01-02 08:00", "Asia/Makassar")
        let jan3Morning = date("2026-01-03 08:00", "Asia/Makassar")
        #expect(DayEngine(plan: plan, dayZero: dayZero, today: jan2Morning, calendar: wita).dayNumber == 0)
        #expect(DayEngine(plan: plan, dayZero: dayZero, today: jan3Morning, calendar: wita).dayNumber == 1)
    }

    @Test func daylightSavingDayStillCountsAsOneDay() {
        // US spring forward: 2026-03-08 has 23 hours. Day numbers must still step by one.
        let ny = calendar("America/New_York")
        let dayZero = date("2026-03-07 10:00", "America/New_York")
        let next = date("2026-03-08 10:00", "America/New_York")
        let after = date("2026-03-09 00:30", "America/New_York")
        #expect(DayEngine(plan: plan, dayZero: dayZero, today: next, calendar: ny).dayNumber == 1)
        #expect(DayEngine(plan: plan, dayZero: dayZero, today: after, calendar: ny).dayNumber == 2)
    }

    @Test func beforeDayZeroIsNegative() {
        let e = engine(day: -1)
        #expect(e.dayNumber == -1)
        #expect(e.currentPhase?.id == "persiapanBenih")
        #expect(e.missedDailyTasks.isEmpty)
    }
}
