import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct AlertPlannerTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()

    /// 2026-01-01 05:00 WIB. Before the 07.00 alert.
    private let dawn = Date(timeIntervalSince1970: 1_767_218_400)

    private func day(_ offset: Int, hour: Int, from start: Date) -> Date {
        let date = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: start))!
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date)!
    }

    private func planner(dayZero: Date? = nil, now: Date? = nil, checks: Set<TaskCheckKey> = [], hour: Int = 7) -> AlertPlanner {
        AlertPlanner(plan: .kangkung, dayZero: dayZero ?? dawn, now: now ?? dawn, calendar: calendar, checks: checks, hour: hour)
    }

    private let dayZeroTasks = ["semai.setup.isi-air", "semai.setup.letakkan-keranjang", "semai.setup.tinggi-air", "semai.setup.sinar"]

    @Test func booksFourteenDailyAlertsAtSevenByDefault() {
        let daily = planner().bookings.filter { $0.kind == .daily }
        #expect(daily.count == 14)
        #expect(daily.map(\.day) == Array(0...13))
        #expect(daily.allSatisfy { $0.trigger.hour == 7 && $0.trigger.minute == 0 })
        #expect(daily.first?.fireDate == day(0, hour: 7, from: dawn))
    }

    @Test func eachDaySaysThatDaysRealTask() {
        let daily = planner().bookings.filter { $0.kind == .daily }
        let byDay = Dictionary(uniqueKeysWithValues: daily.map { ($0.day, $0) })

        #expect(byDay[0]?.body == "Hari ke-0: Isi air biasa (tanpa nutrisi) ke dalam wadah air (+3 tugas lain)")
        #expect(byDay[3]?.body == "Hari ke-3: Periksa rockwool hari ini. Jika mulai terlihat kering, semprot atau teteskan sedikit air agar tetap lembap.")
        #expect(byDay[8]?.body.hasPrefix("Hari ke-8: Campurkan masing-masing 2.5 ml larutan A & B") == true)
        #expect(byDay[8]?.body.hasSuffix("(+2 tugas lain)") == true)
        #expect(byDay[9]?.body == "Hari ke-9: Perhatikan ketersediaan air (+1 tugas lain)")
        #expect(byDay[0]?.title == "HiGrow - Fase Semai")
        #expect(byDay[8]?.title == "HiGrow - Fase Tumbuh")
    }

    @Test func todaysAlertIsSkippedWhenTodaysTasksAreDone() {
        let done = Set(dayZeroTasks.map { TaskCheckKey(taskID: $0, day: 0) })
        let daily = planner(checks: done).bookings.filter { $0.kind == .daily }
        #expect(!daily.map(\.day).contains(0))
        #expect(daily.count == 14)
        #expect(daily.first?.day == 1)
    }

    @Test func todaysAlertStaysWhileOneTaskIsOpen() {
        let almost = Set(dayZeroTasks.dropLast().map { TaskCheckKey(taskID: $0, day: 0) })
        let daily = planner(checks: almost).bookings.filter { $0.kind == .daily }
        #expect(daily.first?.day == 0)
    }

    @Test func alertHourAlreadyPassedStartsTomorrow() {
        let afterSeven = day(0, hour: 8, from: dawn)
        let daily = planner(now: afterSeven).bookings.filter { $0.kind == .daily }
        #expect(daily.first?.day == 1)
        #expect(daily.count == 14)
    }

    @Test func eveningAlertOnlyWhenASetupTaskIsOpen() {
        // Day 3, all four day-0 setup tasks done. The next setup task starts on day 7.
        let now = day(3, hour: 5, from: dawn)
        let done = Set(dayZeroTasks.map { TaskCheckKey(taskID: $0, day: 0) })
        let evenings = planner(now: now, checks: done).bookings.filter { $0.kind == .evening }
        #expect(!evenings.map(\.day).contains(3))
        #expect(!evenings.map(\.day).contains(6))
        #expect(evenings.first?.day == 7)
        #expect(evenings.first?.body == "Belum selesai: Siapkan TDS Meter, PH Meter, dan Nutrisi AB Mix untuk lanjut ke fase berikutnya")
        #expect(evenings.allSatisfy { $0.trigger.hour == 19 })
    }

    @Test func eveningAlertAppearsTodayWhenSetupIsOpen() {
        let evenings = planner().bookings.filter { $0.kind == .evening }
        #expect(evenings.first?.day == 0)
        #expect(evenings.first?.body.hasPrefix("Belum selesai: Isi air biasa") == true)
        #expect(evenings.first?.body.hasSuffix("(+3 lainnya)") == true)
    }

    @Test func neverMoreThanSixtyFourAndSortedWithUniqueIDs() {
        for offset in 0...30 {
            let bookings = planner(now: day(offset, hour: 5, from: dawn)).bookings
            #expect(bookings.count <= AlertPlanner.maxBookings)
            #expect(Set(bookings.map(\.id)).count == bookings.count)
            #expect(bookings.map(\.fireDate) == bookings.map(\.fireDate).sorted())
        }
    }

    @Test func dayZeroEditChangesTheAlerts() {
        let original = planner(dayZero: dawn).bookings.filter { $0.kind == .daily }
        // "Saya mulai 7 hari lalu": Day 0 moves back a week, so today is day 7.
        let earlier = calendar.date(byAdding: .day, value: -7, to: dawn)!
        let edited = planner(dayZero: earlier).bookings.filter { $0.kind == .daily }

        #expect(original.first?.day == 0)
        #expect(edited.first?.day == 7)
        #expect(edited.first?.body.hasPrefix("Hari ke-7:") == true)
        #expect(edited.first?.fireDate == original.first?.fireDate)
        #expect(edited.first?.body != original.first?.body)
    }

    @Test func hourSettingMovesTheAlerts() {
        let bookings = planner(hour: 20).bookings
        #expect(bookings.filter { $0.kind == .daily }.allSatisfy { $0.trigger.hour == 20 })
        #expect(bookings.filter { $0.kind == .evening }.allSatisfy { $0.trigger.hour == 21 })
        #expect(AlertPlanner(plan: .kangkung, dayZero: dawn, now: dawn, calendar: calendar, hour: 99).hour == 23)
    }

    @Test func afterTheLastDayOnlyTheHarvestNudgeIsBooked() {
        let farLater = calendar.date(byAdding: .day, value: -40, to: dawn)!
        let bookings = planner(dayZero: farLater).bookings
        #expect(bookings.count == 14)
        #expect(bookings.allSatisfy { $0.kind == .harvestNudge })
        #expect(bookings.first?.day == 40)
        #expect(bookings.first?.body == "Waktunya panen. Menunggu lebih lama membuat batang kangkung jadi keras.")
        #expect(bookings.allSatisfy { $0.trigger.hour == 7 })
    }

    @Test func nothingBooksBeforeDayZero() {

        // Day 0 is in the future: the first alert is on Day 0.
        let future = calendar.date(byAdding: .day, value: 3, to: dawn)!
        let daily = planner(dayZero: future).bookings.filter { $0.kind == .daily }
        #expect(daily.first?.day == 0)
        #expect(daily.first?.fireDate == day(3, hour: 7, from: dawn))
    }

    @Test func dailyAlertsStopAtDayTwentyEightAndTheNudgeTakesOver() {
        let bookings = planner(dayZero: calendar.date(byAdding: .day, value: -20, to: dawn)!).bookings
        let daily = bookings.filter { $0.kind == .daily }
        let nudges = bookings.filter { $0.kind == .harvestNudge }
        #expect(daily.map(\.day).last == 28)
        #expect(daily.count == 9)
        #expect(nudges.map(\.day) == [29, 30, 31, 32, 33])
        #expect(daily.count + nudges.count == 14)
    }

    @Test func noEveningAlertAfterTheLastDay() {
        let bookings = planner(dayZero: calendar.date(byAdding: .day, value: -30, to: dawn)!).bookings
        #expect(!bookings.contains { $0.kind == .evening })
    }

    @Test func aHarvestedBatchHasNoAlerts() throws {
        let alerts = FakeAlertScheduler()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let defaults = UserDefaults(suiteName: "HiGrowTests.\(UUID().uuidString)")!
        let store = GrowStore(context: ModelContext(container), today: dawn, calendar: calendar, alerts: alerts, defaults: defaults)
        try store.startBatch()
        try store.setDayZero(calendar.date(byAdding: .day, value: -22, to: dawn)!)
        #expect(!alerts.last.isEmpty)
        try store.harvest()
        #expect(alerts.last.isEmpty)
    }
}

/// Records what `GrowStore` asks the scheduler to book.
final class FakeAlertScheduler: AlertScheduling {
    private(set) var calls: [[AlertBooking]] = []
    var last: [AlertBooking] { calls.last ?? [] }
    func replaceAll(with bookings: [AlertBooking]) { calls.append(bookings) }
}

@MainActor
struct GrowStoreAlertTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let dawn = Date(timeIntervalSince1970: 1_767_218_400)

    private func makeStore(alerts: FakeAlertScheduler, defaults: UserDefaults) throws -> GrowStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        return GrowStore(context: ModelContext(container), today: dawn, calendar: calendar, alerts: alerts, defaults: defaults)
    }

    private func freshDefaults() -> UserDefaults {
        let name = "HiGrowTests.\(UUID().uuidString)"
        return UserDefaults(suiteName: name)!
    }

    @Test func rebooksOnDayZeroEditTickUntickAndHourChange() throws {
        let alerts = FakeAlertScheduler()
        let store = try makeStore(alerts: alerts, defaults: freshDefaults())
        try store.startBatch()
        #expect(alerts.calls.isEmpty)

        try store.setDayZero(dawn)
        #expect(alerts.calls.count == 1)
        #expect(alerts.last.first?.day == 0)

        try store.tick("semai.setup.isi-air")
        #expect(alerts.calls.count == 2)

        try store.untick("semai.setup.isi-air")
        #expect(alerts.calls.count == 3)

        store.setAlertHour(9)
        #expect(alerts.calls.count == 4)
        #expect(alerts.last.first?.trigger.hour == 9)

        try store.setDayZero(calendar.date(byAdding: .day, value: -7, to: dawn)!)
        #expect(alerts.last.first?.day == 7)

        store.rebookAlerts()
        #expect(alerts.calls.count == 6)
    }

    @Test func hourIsSavedAsASetting() throws {
        let defaults = freshDefaults()
        let store = try makeStore(alerts: FakeAlertScheduler(), defaults: defaults)
        #expect(AlertSettings.hour(defaults: defaults) == 7)
        store.setAlertHour(18)
        #expect(AlertSettings.hour(defaults: defaults) == 18)
    }

    @Test func noBatchClearsTheAlerts() throws {
        let alerts = FakeAlertScheduler()
        let store = try makeStore(alerts: alerts, defaults: freshDefaults())
        store.rebookAlerts()
        #expect(alerts.calls.count == 1)
        #expect(alerts.last.isEmpty)
    }
}
