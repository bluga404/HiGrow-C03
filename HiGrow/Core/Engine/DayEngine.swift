import Foundation

/// One tick the grower made. Setup tasks count as done once any check exists for the ID.
/// Daily tasks are done for one `day` only.
struct TaskCheckKey: Hashable {
    let taskID: String
    let day: Int
}

/// Pure day logic (DECISIONS B1, B3, B4, B11). No UI, no storage, never reads the clock:
/// the caller passes `today`.
struct DayEngine {
    /// The harvest window opens on this day (B4).
    static let harvestWindowStartDay = 21
    /// Last day of the plan.
    static let lastDay = GrowPlan.growDays.upperBound

    let plan: GrowPlan
    let dayZero: Date
    let today: Date
    let calendar: Calendar
    let checks: Set<TaskCheckKey>

    init(plan: GrowPlan, dayZero: Date, today: Date, calendar: Calendar, checks: Set<TaskCheckKey> = []) {
        self.plan = plan
        self.dayZero = dayZero
        self.today = today
        self.calendar = calendar
        self.checks = checks
    }

    /// Calendar days between the start of Day 0 and the start of today.
    /// A new day starts at local midnight in `calendar`'s time zone. Negative before Day 0.
    var dayNumber: Int {
        let start = calendar.startOfDay(for: dayZero)
        let now = calendar.startOfDay(for: today)
        return calendar.dateComponents([.day], from: start, to: now).day ?? 0
    }

    /// The phase that holds today. After the last phase, the last phase stays current.
    var currentPhase: PlanPhase? {
        let day = dayNumber
        if let phase = plan.phases.first(where: { $0.days.contains(day) }) {
            return phase
        }
        guard let last = plan.phases.last, day > last.days.upperBound else { return nil }
        return last
    }

    /// Tasks whose day range holds today.
    var todayTasks: [PlanTask] {
        let day = dayNumber
        return plan.tasks.filter { $0.days.contains(day) }
    }

    /// Setup tasks from Day 0 on that were not ticked. They stay until done, today's included.
    /// Tasks before Day 0 (tools, seeds) are not nagged once the grow has started.
    var openSetupTasks: [PlanTask] {
        let day = dayNumber
        return plan.tasks.filter { task in
            task.kind == .setup
                && task.days.upperBound >= 0
                && task.days.lowerBound <= day
                && !isSetupDone(task)
        }
    }

    /// Daily tasks that were due yesterday and not ticked. They show as "terlewat"
    /// for one day, then drop off.
    var missedDailyTasks: [PlanTask] {
        let yesterday = dayNumber - 1
        guard yesterday >= 0 else { return [] }
        return plan.tasks.filter { task in
            task.kind == .daily
                && task.days.contains(yesterday)
                && !checks.contains(TaskCheckKey(taskID: task.id, day: yesterday))
        }
    }

    /// Days left until Day 28. Zero from Day 28 on.
    var daysToHarvest: Int {
        max(0, Self.lastDay - dayNumber)
    }

    /// Open from Day 21 on.
    var isHarvestWindowOpen: Bool {
        dayNumber >= Self.harvestWindowStartDay
    }

    var isPastLastDay: Bool {
        dayNumber > Self.lastDay
    }

    private func isSetupDone(_ task: PlanTask) -> Bool {
        checks.contains { $0.taskID == task.id }
    }
}
