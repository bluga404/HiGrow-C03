import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct RegrowTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let noon = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB
    private let dawn = Date(timeIntervalSince1970: 1_767_218_400) // 05:00 WIB, before the 07.00 alert

    private let regrow = GrowPlan.kangkungRegrow

    private func makeStore(sprout: SproutAlertScheduling? = nil, alerts: AlertScheduling? = nil) throws -> GrowStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let defaults = UserDefaults(suiteName: "HiGrowTests.\(UUID().uuidString)")!
        return GrowStore(context: ModelContext(container), today: noon, calendar: calendar,
                         alerts: alerts, defaults: defaults, sproutAlerts: sprout)
    }

    /// A store with a first batch grown to day `day` and harvested.
    private func harvestedStore(day: Int = 25) throws -> GrowStore {
        let store = try makeStore()
        try store.startBatch()
        try store.setDayZero(noon.addingTimeInterval(-Double(day) * 86400))
        try store.harvest()
        return store
    }

    // MARK: The plan

    @Test func theRegrowPlanCoversDayZeroToFourteenWithNoGapOrOverlap() {
        let phases = regrow.phases
        #expect(phases.first?.days.lowerBound == 0)
        #expect(phases.last?.days.upperBound == 14)
        for (previous, next) in zip(phases, phases.dropFirst()) {
            #expect(next.days.lowerBound == previous.days.upperBound + 1, "\(previous.id) to \(next.id)")
        }
        #expect(regrow.lastDay == 14)
        #expect(regrow.growDays == 0...14)
    }

    @Test func everyRegrowDayHasTasks() {
        for day in regrow.growDays {
            #expect(regrow.tasks.contains { $0.days.contains(day) }, "day \(day) has no tasks")
        }
    }

    @Test func regrowTasksStayInsideTheirPhaseAndHaveUniqueIDs() {
        for phase in regrow.phases {
            for task in phase.tasks {
                #expect(phase.days.contains(task.days.lowerBound) && phase.days.contains(task.days.upperBound), "\(task.id)")
            }
        }
        let ids = regrow.tasks.map(\.id)
        #expect(Set(ids).count == ids.count)
        // No clash with the first plan, so ticks never mix.
        #expect(Set(ids).isDisjoint(with: Set(GrowPlan.kangkung.tasks.map(\.id))))
    }

    @Test func theRegrowStepsFollowDecisionB5() {
        let texts = regrow.tasks.map(\.text)
        #expect(texts.contains { $0.contains("3-5 cm di atas rockwool") })
        #expect(texts.contains { $0.contains("air nutrisi baru 800 PPM") })
        #expect(texts.contains { $0.contains("1.200 PPM") })
        #expect(regrow.harvestWindowStartDay == 10)
        #expect(regrow.tasks.first { $0.id == "regrow.setup.potong" }?.days == 0...0)
        #expect(regrow.tasks.first { $0.id == "regrow.setup.mix-800" }?.days == 0...0)
    }

    @Test func thePlanIsFoundByItsID() {
        #expect(GrowPlan.plan(id: "kangkung") == .kangkung)
        #expect(GrowPlan.plan(id: "kangkungRegrow") == regrow)
        #expect(GrowPlan.plan(id: "other") == nil)
        #expect(GrowPlan.kangkung.lastDay == 28)
        #expect(GrowPlan.kangkung.harvestWindowStartDay == 21)
    }

    // MARK: DayEngine and AlertPlanner on the regrow plan

    private func engine(day: Int) -> DayEngine {
        DayEngine(plan: regrow, dayZero: noon, today: noon.addingTimeInterval(Double(day) * 86400), calendar: calendar)
    }

    @Test func dayEngineUsesTheRegrowDays() {
        #expect(!engine(day: 9).isHarvestWindowOpen)
        #expect(engine(day: 10).isHarvestWindowOpen)
        #expect(engine(day: 14).daysToHarvest == 0)
        #expect(!engine(day: 14).isPastLastDay)
        #expect(engine(day: 15).isPastLastDay)
        #expect(engine(day: 0).currentPhase?.id == "regrowTunas")
        #expect(engine(day: 5).currentPhase?.id == "regrowRimbun")
        #expect(engine(day: 12).currentPhase?.id == "regrowPanen")
        #expect(engine(day: 0).openSetupTasks.map(\.id) == ["regrow.setup.potong", "regrow.setup.mix-800"])
    }

    @Test func theHeightCardOpensFromDayTenOfARegrow() {
        func prompt(_ day: Int) -> HarvestPrompt { HarvestPrompt(engine: engine(day: day), status: .growing) }
        #expect(prompt(9) == .none)
        #expect(prompt(10) == .askHeight)
        #expect(prompt(14) == .askHeight)
        #expect(prompt(15) == .nudge)
    }

    @Test func alertPlannerBooksTheRegrowPlanAndThenTheNudge() {
        let planner = AlertPlanner(plan: regrow, dayZero: calendar.date(byAdding: .day, value: -12, to: dawn)!, now: dawn, calendar: calendar)
        let bookings = planner.bookings
        let daily = bookings.filter { $0.kind == .daily }
        let nudges = bookings.filter { $0.kind == .harvestNudge }
        #expect(daily.map(\.day) == [12, 13, 14])
        #expect(nudges.first?.day == 15)
        #expect(daily.count + nudges.count == 14)
        #expect(daily.first?.title == "HiGrow - Fase Panen Lagi")
        #expect(bookings.count <= AlertPlanner.maxBookings)
    }

    // MARK: Panen lagi

    @Test func panenLagiMakesALinkedBatchOnTheRegrowPlan() throws {
        let store = try harvestedStore()
        let parent = try #require(store.batch)
        #expect(store.canRegrow)

        let child = try #require(try store.startRegrow())

        #expect(child.previous === parent)
        #expect(parent.regrows.contains { $0 === child })
        #expect(child.regrowCount == parent.regrowCount + 1)
        #expect(child.regrowCount == 1)
        #expect(child.planID == "kangkungRegrow")
        #expect(child.status == .growing)
        #expect(child.dayZero == noon)
        #expect(store.batch === child)
        #expect(store.plan == regrow)
        #expect(store.dayNumber == 0)
        #expect(store.currentPhase?.id == "regrowTunas")
        #expect(parent.status == .harvested)
    }

    @Test func theRegrowUsesTheRightPPMTarget() throws {
        let store = try harvestedStore()
        try store.startRegrow()
        #expect(store.ppmTarget?.ppm == 800)
        store.today = noon.addingTimeInterval(7 * 86400)
        #expect(store.ppmTarget?.ppm == 1200)
    }

    @Test func atMostTwoRegrowsThenOnlyTanamBaru() throws {
        let store = try harvestedStore()
        #expect(store.canRegrow)                          // 1st offer

        try store.startRegrow()                           // regrow 1
        store.today = noon.addingTimeInterval(12 * 86400)
        try store.harvest()
        #expect(store.canRegrow)                          // 2nd offer

        try store.startRegrow()                           // regrow 2
        store.today = noon.addingTimeInterval(24 * 86400)
        try store.harvest()
        #expect(store.batch?.regrowCount == 2)
        #expect(!store.canRegrow)                         // 3rd offer: Tanam baru only
        #expect(try store.startRegrow() == nil)
    }

    @Test func everyHarvestSavesItsOwnCard() throws {
        let store = try harvestedStore(day: 25)
        try store.startRegrow()
        store.today = noon.addingTimeInterval(12 * 86400)
        try store.harvest()

        let cards = try store.context.fetch(FetchDescriptor<HarvestCard>())
        #expect(cards.count == 2)
        #expect(Set(cards.compactMap { $0.batch.map(ObjectIdentifier.init) }).count == 2)
        #expect(cards.map(\.daysTaken).sorted() == [12, 25])
        #expect(store.harvestCard?.daysTaken == 12)
    }

    @Test func panenLagiIsRefusedUntilHarvested() throws {
        let store = try makeStore()
        try store.startBatch()
        try store.setDayZero(noon)
        #expect(!store.canRegrow)
        #expect(try store.startRegrow() == nil)
    }

    // MARK: Tanam baru

    @Test func tanamBaruStartsAtPersiapanBenihAndSkipsToolsThatAreOwned() throws {
        let sprout = FakeSproutAlerts()
        let store = try makeStore(sprout: sprout)
        for id in ToolCatalog.ids {
            try store.setTool(id, owned: true)
        }
        try store.startBatch()
        try store.setDayZero(noon.addingTimeInterval(-25 * 86400))
        try store.harvest()
        #expect(store.ownsAllTools(ToolCatalog.ids))      // the shopping list is skipped

        let fresh = try store.startNewGrow()

        #expect(fresh.status == .preparing)
        #expect(fresh.planID == "kangkung")
        #expect(fresh.previous == nil)
        #expect(fresh.regrowCount == 0)
        #expect(fresh.dayZero == nil)
        #expect(store.batch === fresh)
        #expect(store.plan == .kangkung)
        #expect(sprout.booked.count == 1)                 // the dark rest alert
        #expect(store.ownsAllTools(ToolCatalog.ids))      // tool rows are kept
        #expect(try store.context.fetch(FetchDescriptor<ToolItem>()).count == 12)
    }

    @Test func tanamBaruAfterAHarvestKeepsTheOldHarvestCard() throws {
        let store = try harvestedStore()
        try store.startNewGrow()
        #expect(try store.context.fetch(FetchDescriptor<HarvestCard>()).count == 1)
        #expect(store.batch?.status == .preparing)
    }

    @Test func aNewGrowClearsTheOldAlerts() throws {
        let alerts = FakeAlertScheduler()
        let store = try makeStore(alerts: alerts)
        try store.startBatch()
        try store.setDayZero(noon.addingTimeInterval(-25 * 86400))
        try store.harvest()
        try store.startNewGrow()
        #expect(alerts.last.isEmpty)
    }
}
