import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct StopGrowTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let noon = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB

    private final class FakeProblemAlertsStop: ProblemAlertScheduling {
        private(set) var cancelCount = 0
        func book(at fireDate: Date, sign: ProblemSign) {}
        func cancel() { cancelCount += 1 }
    }

    private struct Fixture {
        let store: GrowStore
        let alerts: FakeAlertScheduler
        let sprout: FakeSproutAlerts
        let problem: FakeProblemAlertsStop
    }

    private func makeFixture(growing day: Int? = 5) throws -> Fixture {
        let alerts = FakeAlertScheduler()
        let sprout = FakeSproutAlerts()
        let problem = FakeProblemAlertsStop()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let defaults = UserDefaults(suiteName: "HiGrowTests.\(UUID().uuidString)")!
        let store = GrowStore(context: ModelContext(container), today: noon, calendar: calendar, alerts: alerts,
                              defaults: defaults, sproutAlerts: sprout, problemAlerts: problem)
        try store.startBatch()
        if let day {
            try store.setDayZero(noon.addingTimeInterval(-Double(day) * 86400))
        }
        return Fixture(store: store, alerts: alerts, sprout: sprout, problem: problem)
    }

    @Test func stoppingSetsTheStatusAndSavesTheReason() throws {
        let f = try makeFixture()
        #expect(f.store.canStop)

        try f.store.stopGrow(reason: .mati)

        #expect(f.store.batch?.status == .stopped)
        #expect(f.store.batch?.stopReason == .mati)
        #expect(!f.store.canStop)
    }

    @Test func everyReasonIsSaved() throws {
        for reason in StopReason.allCases {
            let f = try makeFixture()
            try f.store.stopGrow(reason: reason)
            #expect(f.store.batch?.stopReason == reason)
        }
        #expect(StopReason.allCases.map(\.title) == ["Mati", "Tidak tumbuh", "Lainnya"])
    }

    @Test func allBookedAlertsAreCancelled() throws {
        let f = try makeFixture()
        f.store.bookFirstSproutCheck()
        try f.store.reportProblem(.layu)
        #expect(!f.alerts.last.isEmpty)                 // daily alerts are booked while growing

        try f.store.stopGrow(reason: .tidakTumbuh)

        #expect(f.alerts.last.isEmpty)                  // AlertScheduler gets an empty list
        #expect(f.sprout.cancelCount == 1)
        #expect(f.problem.cancelCount == 1)
    }

    @Test func aStoppedGrowGetsNoAlertsEvenWhenBookedAgain() throws {
        let f = try makeFixture()
        try f.store.stopGrow(reason: .lainnya)
        f.store.today = noon.addingTimeInterval(86400)   // next day, app opened
        f.store.rebookAlerts()
        #expect(f.alerts.last.isEmpty)
    }

    @Test func stoppingWhilePreparingAlsoWorks() throws {
        let f = try makeFixture(growing: nil)
        #expect(f.store.batch?.status == .preparing)
        try f.store.stopGrow(reason: .tidakTumbuh)
        #expect(f.store.batch?.status == .stopped)
        #expect(f.sprout.cancelCount == 1)
    }

    @Test func theStoppedGrowStaysInHistory() throws {
        let f = try makeFixture()
        try f.store.tick("semai.setup.isi-air")
        try f.store.recordPPM(reading: 300, liters: 1)
        try f.store.stopGrow(reason: .mati)

        let all = try f.store.context.fetch(FetchDescriptor<GrowBatch>())
        #expect(all.count == 1)
        #expect(all.first?.status == .stopped)
        #expect(f.store.stoppedBatches.count == 1)
        // The checks and readings are kept with it.
        #expect(try f.store.context.fetch(FetchDescriptor<TaskCheck>()).count == 1)
        #expect(try f.store.context.fetch(FetchDescriptor<PPMReading>()).isEmpty)   // 5 is Fase Semai: no PPM saved
    }

    @Test func theStoppedGrowIsStillThereAfterReopening() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let context = ModelContext(container)
        let first = GrowStore(context: context, today: noon, calendar: calendar)
        try first.startBatch()
        try first.setDayZero(noon.addingTimeInterval(-3 * 86400))
        try first.stopGrow(reason: .lainnya)

        let reopened = GrowStore(context: context, today: noon, calendar: calendar)
        #expect(reopened.batch?.status == .stopped)
        #expect(reopened.batch?.stopReason == .lainnya)
    }

    @Test func nothingToStopWhenHarvestedOrStopped() throws {
        let f = try makeFixture(growing: 25)
        try f.store.harvest()
        #expect(!f.store.canStop)
        try f.store.stopGrow(reason: .mati)              // ignored
        #expect(f.store.batch?.status == .harvested)

        let g = try makeFixture()
        try g.store.stopGrow(reason: .mati)
        try g.store.stopGrow(reason: .lainnya)           // second stop is ignored
        #expect(g.store.batch?.stopReason == .mati)
    }

    @Test func tanamBaruAfterStoppingStartsAFreshBatchAndKeepsTheOldOne() throws {
        let f = try makeFixture()
        for id in ToolCatalog.ids {
            try f.store.setTool(id, owned: true)
        }
        try f.store.stopGrow(reason: .mati)
        let old = try #require(f.store.batch)
        #expect(f.store.ownsAllTools(ToolCatalog.ids))    // so the shopping list is skipped

        let fresh = try f.store.startNewGrow()

        #expect(fresh !== old)
        #expect(fresh.status == .preparing)
        #expect(fresh.planID == "kangkung")
        #expect(fresh.stopReason == nil)
        #expect(f.store.batch === fresh)
        #expect(f.sprout.booked.count == 1)               // the dark rest alert of the new grow
        #expect(old.status == .stopped)
        #expect(try f.store.context.fetch(FetchDescriptor<GrowBatch>()).count == 2)
        #expect(f.store.canStop)                          // the new grow can be stopped too
    }
}
