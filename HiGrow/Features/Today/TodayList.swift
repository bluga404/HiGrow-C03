import Foundation

/// What the Today list shows, worked out from `DayEngine` (no UI).
/// Open setup tasks come first ("wajib"), then today's other tasks, then missed daily tasks ("terlewat").
struct TodayList: Equatable {
    /// Setup tasks not ticked yet, including ones from earlier days.
    let openSetup: [PlanTask]
    /// Today's tasks that are not open setup tasks (daily tasks, and setup tasks already done).
    let today: [PlanTask]
    /// Daily tasks from yesterday that were not ticked.
    let missed: [PlanTask]
    /// The day the missed tasks belong to. Ticking a missed task saves a check for this day.
    let missedDay: Int

    var isEmpty: Bool { openSetup.isEmpty && today.isEmpty && missed.isEmpty }

    init(engine: DayEngine) {
        let open = engine.openSetupTasks
        let openIDs = Set(open.map(\.id))
        self.openSetup = open
        self.today = engine.todayTasks.filter { !openIDs.contains($0.id) }
        self.missed = engine.missedDailyTasks
        self.missedDay = engine.dayNumber - 1
    }
}
