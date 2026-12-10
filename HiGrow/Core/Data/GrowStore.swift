import Foundation
import Observation
import SwiftData

/// The one place views talk to (B7). It saves data through SwiftData and reads the
/// current state from `DayEngine`. It never reads the clock: the caller sets `today`
/// (and `calendar`), so tests can fake the date.
@Observable
final class GrowStore {
    let context: ModelContext
    let plan: GrowPlan
    var calendar: Calendar
    /// Set this to the current date when the app opens or comes to the front.
    var today: Date

    /// The batch being grown or prepared. Nil until `startBatch` is called.
    private(set) var batch: GrowBatch?

    /// Books the local alerts. Nil in tests that do not need it.
    let alerts: AlertScheduling?
    /// Hour of the daily alert.
    private(set) var alertHour: Int
    private let defaults: UserDefaults

    init(context: ModelContext,
         plan: GrowPlan = .kangkung,
         today: Date,
         calendar: Calendar,
         alerts: AlertScheduling? = nil,
         alertHour: Int = AlertPlanner.defaultHour,
         defaults: UserDefaults = .standard) {
        self.context = context
        self.plan = plan
        self.today = today
        self.calendar = calendar
        self.alerts = alerts
        self.alertHour = alertHour
        self.defaults = defaults
        self.batch = Self.loadActiveBatch(in: context)
    }

    // MARK: - Batch

    /// Starts a new batch in `preparing`. Pass `previous` for a regrow.
    @discardableResult
    func startBatch(planID: String? = nil, previous: GrowBatch? = nil) throws -> GrowBatch {
        let regrowCount = previous.map { $0.regrowCount + 1 } ?? 0
        let batch = GrowBatch(planID: planID ?? plan.id, status: .preparing, regrowCount: regrowCount, previous: previous)
        context.insert(batch)
        try context.save()
        self.batch = batch
        return batch
    }

    /// Sets Day 0, or edits it when already set ("Saya mulai kemarin"). A preparing batch starts growing.
    func setDayZero(_ date: Date) throws {
        guard let batch else { return }
        batch.dayZero = date
        if batch.status == .preparing {
            batch.status = .growing
        }
        try context.save()
        rebookAlerts()
    }

    // MARK: - Ticks

    /// Saves a `TaskCheck` for `day` (default: today's day number). Ticking twice saves one check.
    func tick(_ taskID: String, day: Int? = nil) throws {
        guard let batch, let engine else { return }
        let day = day ?? engine.dayNumber
        guard !isTicked(taskID, day: day) else { return }
        let check = TaskCheck(taskID: taskID, day: day, doneAt: today, batch: batch)
        context.insert(check)
        try context.save()
        rebookAlerts()
    }

    /// Deletes the `TaskCheck` for `day` (default: today's day number).
    /// A setup task has one check for the whole grow, so it is removed whatever its day.
    func untick(_ taskID: String, day: Int? = nil) throws {
        guard let engine else { return }
        let day = day ?? engine.dayNumber
        let found = checks(for: taskID, day: isSetup(taskID) ? nil : day)
        for check in found {
            context.delete(check)
        }
        try context.save()
        rebookAlerts()
    }

    /// True when the task is ticked: setup tasks once, daily tasks for today.
    func isDone(_ taskID: String) -> Bool {
        guard let engine else { return false }
        return isTicked(taskID, day: engine.dayNumber)
    }

    // MARK: - Alerts

    /// Books the alerts again from the current state. Call it on app open, after a phase change,
    /// after a Day 0 edit (done inside `setDayZero`), and after an hour change.
    func rebookAlerts() {
        guard let alerts else { return }
        guard let batch, let dayZero = batch.dayZero, batch.status == .growing else {
            alerts.replaceAll(with: [])
            return
        }
        let planner = AlertPlanner(
            plan: plan,
            dayZero: dayZero,
            now: today,
            calendar: calendar,
            checks: Set(batch.taskChecks.map { TaskCheckKey(taskID: $0.taskID, day: $0.day) }),
            hour: alertHour
        )
        alerts.replaceAll(with: planner.bookings)
    }

    /// Changes the hour of the daily alert, saves it as a setting and books again.
    func setAlertHour(_ hour: Int) {
        alertHour = min(max(hour, 0), 23)
        AlertSettings.setHour(alertHour, defaults: defaults)
        rebookAlerts()
    }

    // MARK: - Current state (from DayEngine)

    /// Nil until the batch has a Day 0.
    var engine: DayEngine? {
        guard let batch, let dayZero = batch.dayZero else { return nil }
        let keys = Set(batch.taskChecks.map { TaskCheckKey(taskID: $0.taskID, day: $0.day) })
        return DayEngine(plan: plan, dayZero: dayZero, today: today, calendar: calendar, checks: keys)
    }

    var dayNumber: Int? { engine?.dayNumber }
    var currentPhase: PlanPhase? { engine?.currentPhase }
    var todayTasks: [PlanTask] { engine?.todayTasks ?? [] }
    var missedDailyTasks: [PlanTask] { engine?.missedDailyTasks ?? [] }
    var openSetupTasks: [PlanTask] { engine?.openSetupTasks ?? [] }

    // MARK: - Private

    private func isSetup(_ taskID: String) -> Bool {
        plan.tasks.first { $0.id == taskID }?.kind == .setup
    }

    private func isTicked(_ taskID: String, day: Int) -> Bool {
        !checks(for: taskID, day: isSetup(taskID) ? nil : day).isEmpty
    }

    private func checks(for taskID: String, day: Int?) -> [TaskCheck] {
        guard let batch else { return [] }
        return batch.taskChecks.filter { $0.taskID == taskID && (day == nil || $0.day == day) }
    }

    private static func loadActiveBatch(in context: ModelContext) -> GrowBatch? {
        let all = (try? context.fetch(FetchDescriptor<GrowBatch>())) ?? []
        return all.last { $0.status == .preparing || $0.status == .growing }
    }
}
