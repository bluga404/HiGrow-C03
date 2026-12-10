import Foundation
import SwiftData
import Testing
@testable import HiGrow

final class FakeSproutAlerts: SproutAlertScheduling {
    private(set) var booked: [Date] = []
    private(set) var cancelCount = 0
    func book(at fireDate: Date) { booked.append(fireDate) }
    func cancel() { cancelCount += 1 }
}

@MainActor
struct SproutCheckTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let noon = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB

    private func makeStore(sprout: FakeSproutAlerts = FakeSproutAlerts(), alerts: FakeAlertScheduler? = nil) throws -> GrowStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let defaults = UserDefaults(suiteName: "HiGrowTests.\(UUID().uuidString)")!
        let store = GrowStore(context: ModelContext(container), today: noon, calendar: calendar,
                              alerts: alerts, defaults: defaults, sproutAlerts: sprout)
        try store.startBatch()
        return store
    }

    private var dayLater: Date { noon.addingTimeInterval(24 * 3600) }

    @Test func firstSproutCheckIsBookedTwentyFourHoursOut() throws {
        let sprout = FakeSproutAlerts()
        let store = try makeStore(sprout: sprout)
        store.bookFirstSproutCheck()
        #expect(sprout.booked == [dayLater])
    }

    @Test func sudahMunculSetsDayZeroAndStartsSemai() throws {
        let sprout = FakeSproutAlerts()
        let store = try makeStore(sprout: sprout)
        #expect(store.dayNumber == nil)

        let outcome = try store.answerSproutCheck(.sprouted)

        #expect(outcome == .started)
        #expect(store.batch?.status == .growing)
        #expect(store.dayNumber == 0)
        #expect(store.currentPhase?.id == "semai")
        #expect(store.sproutChecks.map(\.result) == [.sprouted])
        #expect(store.sproutChecks.first?.at == noon)
        #expect(sprout.cancelCount == 1)
        #expect(sprout.booked.isEmpty)
    }

    @Test func sudahMunculCanUseAnEditedDate() throws {
        let store = try makeStore()
        let yesterday = noon.addingTimeInterval(-24 * 3600)
        try store.answerSproutCheck(.sprouted, dayZero: yesterday)
        #expect(store.dayNumber == 1)
    }

    @Test func belumAsksAgainInTwentyFourHours() throws {
        let sprout = FakeSproutAlerts()
        let store = try makeStore(sprout: sprout)

        let outcome = try store.answerSproutCheck(.notYet)

        #expect(outcome == .askAgain(dayLater))
        #expect(sprout.booked == [dayLater])
        #expect(store.sproutChecks.map(\.result) == [.notYet])
        #expect(store.batch?.status == .preparing)
        #expect(store.dayNumber == nil)
    }

    @Test func secondBelumAsksAgainToo() throws {
        let sprout = FakeSproutAlerts()
        let store = try makeStore(sprout: sprout)
        try store.answerSproutCheck(.notYet)
        store.today = dayLater
        let outcome = try store.answerSproutCheck(.notYet)

        #expect(outcome == .askAgain(dayLater.addingTimeInterval(24 * 3600)))
        #expect(store.notYetCount == 2)
        #expect(sprout.booked.count == 2)
    }

    @Test func thirdBelumOpensTheFixPath() throws {
        let sprout = FakeSproutAlerts()
        let store = try makeStore(sprout: sprout)
        try store.answerSproutCheck(.notYet)
        store.today = dayLater
        try store.answerSproutCheck(.notYet)
        store.today = dayLater.addingTimeInterval(24 * 3600)
        let outcome = try store.answerSproutCheck(.notYet)

        #expect(outcome == .notGrowing)
        #expect(store.notYetCount == 3)
        #expect(store.sproutChecks.count == 3)
        #expect(sprout.booked.count == 2)   // no new ask after the third
        #expect(sprout.cancelCount == 1)
        #expect(store.batch?.status == .preparing)
        #expect(store.dayNumber == nil)
    }

    @Test func sproutedAfterTwoBelumStillStarts() throws {
        let store = try makeStore()
        try store.answerSproutCheck(.notYet)
        try store.answerSproutCheck(.notYet)
        let outcome = try store.answerSproutCheck(.sprouted)
        #expect(outcome == .started)
        #expect(store.sproutChecks.map(\.result) == [.notYet, .notYet, .sprouted])
        #expect(store.batch?.status == .growing)
    }

    @Test func sproutChecksAreSavedInTheDatabase() throws {
        let store = try makeStore()
        try store.answerSproutCheck(.notYet)
        try store.answerSproutCheck(.sprouted)
        let rows = try store.context.fetch(FetchDescriptor<SproutCheck>())
        #expect(rows.count == 2)
        #expect(rows.allSatisfy { $0.batch === store.batch })
    }

    @Test func startingGrowthBooksDailyAlerts() throws {
        let alerts = FakeAlertScheduler()
        let store = try makeStore(alerts: alerts)
        try store.answerSproutCheck(.sprouted)
        #expect(alerts.last.first?.day == 0)
    }

    @Test func tappedSproutAlertOpensTheSproutCheck() {
        let info: [AnyHashable: Any] = [SproutAlert.routeKey: SproutAlert.routeValue]
        #expect(SproutAlert.opensSproutCheck(info))
        #expect(!SproutAlert.opensSproutCheck([:]))
        #expect(!SproutAlert.opensSproutCheck([SproutAlert.routeKey: "other"]))
    }

    @Test func oldSproutTickBoxIsGone() {
        #expect(!GrowPlan.kangkung.tasks.map(\.id).contains("benih.setup.cek-sprout"))
        #expect(!GrowPlan.kangkung.tasks.map(\.text).contains { $0.hasPrefix("Pastikan sprout") })
    }
}
