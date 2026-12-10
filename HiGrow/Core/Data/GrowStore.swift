import Foundation
import Observation
import SwiftData

/// The one place views talk to (B7). It saves data through SwiftData and reads the
/// current state from `DayEngine`. It never reads the clock: the caller sets `today`
/// (and `calendar`), so tests can fake the date.
@Observable
final class GrowStore {
    let context: ModelContext
    /// The plan used when there is no batch yet.
    let defaultPlan: GrowPlan
    var calendar: Calendar
    /// Set this to the current date when the app opens or comes to the front.
    var today: Date

    /// The batch being grown or prepared. Nil until `startBatch` is called.
    private(set) var batch: GrowBatch?

    /// The saved tool answers (shopping list). Kept for "Tanam baru".
    private(set) var toolItems: [ToolItem] = []

    /// Books the local alerts. Nil in tests that do not need it.
    let alerts: AlertScheduling?
    /// Hour of the daily alert.
    private(set) var alertHour: Int
    private let defaults: UserDefaults
    /// Books the "Cek kecambahmu" alert. Nil in tests that do not need it.
    let sproutAlerts: SproutAlertScheduling?
    /// Books the "check again tomorrow" alert on fix cards. Nil in tests that do not need it.
    let problemAlerts: ProblemAlertScheduling?

    init(context: ModelContext,
         plan: GrowPlan = .kangkung,
         today: Date,
         calendar: Calendar,
         alerts: AlertScheduling? = nil,
         alertHour: Int = AlertPlanner.defaultHour,
         defaults: UserDefaults = .standard,
         sproutAlerts: SproutAlertScheduling? = nil,
         problemAlerts: ProblemAlertScheduling? = nil) {
        self.context = context
        self.defaultPlan = plan
        self.today = today
        self.calendar = calendar
        self.alerts = alerts
        self.alertHour = alertHour
        self.defaults = defaults
        self.sproutAlerts = sproutAlerts
        self.problemAlerts = problemAlerts
        self.batch = Self.loadActiveBatch(in: context)
        self.toolItems = (try? context.fetch(FetchDescriptor<ToolItem>())) ?? []
    }

    /// The plan of the current batch (`kangkung`, or `kangkungRegrow` after "Panen lagi").
    var plan: GrowPlan {
        batch.flatMap { GrowPlan.plan(id: $0.planID) } ?? defaultPlan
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

    // MARK: - Berhenti tanam (B10)

    /// True while there is a grow to stop.
    var canStop: Bool {
        batch.map { $0.status == .preparing || $0.status == .growing } ?? false
    }

    /// Stops the grow: the status becomes `stopped`, the reason is saved, and every booked alert is
    /// cancelled (daily, evening, "Cek kecambahmu" and "check again"). The batch stays in history.
    /// The reason is kept on the phone only.
    func stopGrow(reason: StopReason) throws {
        guard let batch, canStop else { return }
        batch.status = .stopped
        batch.stopReason = reason
        try context.save()
        rebookAlerts()           // a stopped batch has no alerts: this clears them
        sproutAlerts?.cancel()
        problemAlerts?.cancel()
    }

    /// Stopped grows, newest last. They are never deleted.
    var stoppedBatches: [GrowBatch] {
        ((try? context.fetch(FetchDescriptor<GrowBatch>())) ?? []).filter { $0.status == .stopped }
    }

    // MARK: - Panen lagi / Tanam baru (B5, D5)

    /// At most this many regrows follow a first grow. Then only "Tanam baru" is offered.
    static let maxRegrows = 2

    /// True when the batch is harvested and fewer than two regrows were made.
    var canRegrow: Bool {
        guard let batch else { return false }
        return batch.status == .harvested && batch.regrowCount < Self.maxRegrows
    }

    /// "Panen lagi": a new batch linked to the harvested one. It uses the regrow plan, Day 0 is today
    /// and `regrowCount` goes up by 1. Returns nil when a regrow is not allowed.
    @discardableResult
    func startRegrow() throws -> GrowBatch? {
        guard canRegrow, let parent = batch else { return nil }
        let regrow = GrowBatch(
            planID: GrowPlan.kangkungRegrow.id,
            dayZero: today,
            status: .growing,
            regrowCount: parent.regrowCount + 1,
            previous: parent
        )
        context.insert(regrow)
        try context.save()
        batch = regrow
        rebookAlerts()
        return regrow
    }

    /// "Tanam baru": a new batch with the normal plan. It starts at Persiapan Benih (the dark rest)
    /// and books the first "Cek kecambahmu" alert. The tool rows stay, so the shopping list is not asked again.
    @discardableResult
    func startNewGrow() throws -> GrowBatch {
        let fresh = try startBatch(planID: defaultPlan.id)
        bookFirstSproutCheck()
        rebookAlerts()   // the new batch has no Day 0 yet, so this clears the old alerts
        return fresh
    }

    // MARK: - Harvest (B4, D5)

    /// The harvest card of the current batch, if it was harvested.
    var harvestCard: HarvestCard? {
        batch?.harvestCards.sorted { $0.at > $1.at }.first
    }

    /// Saves the harvest card (date = today, days taken = the grow day, optional photo) and sets the
    /// batch to `harvested`. Alerts for this batch are cancelled. Returns nil unless the batch is growing.
    @discardableResult
    func harvest(photo: Data? = nil) throws -> HarvestCard? {
        guard let batch, batch.status == .growing, let engine else { return nil }
        let card = HarvestCard(at: today, daysTaken: max(0, engine.dayNumber), photo: photo, batch: batch)
        context.insert(card)
        batch.status = .harvested
        try context.save()
        rebookAlerts()           // a harvested batch has no alerts: this clears them
        problemAlerts?.cancel()
        return card
    }

    // MARK: - "Ada masalah?" (D4)

    /// The fix card for a sign, from `ProblemRules`. It uses the grow day, the last PPM reading and
    /// on how many earlier days this sign was picked. Nothing is saved.
    func problemAdvice(for sign: ProblemSign) -> ProblemAdvice {
        ProblemRules(
            sign: sign,
            day: dayNumber,
            lastPPM: ppmReadings.first?.ppm,
            earlierDays: earlierDaysPicked(sign),
            plan: plan
        ).advice
    }

    /// Saves that the user picked the sign, books "check again" for tomorrow at the alert hour,
    /// and returns the fix card.
    @discardableResult
    func reportProblem(_ sign: ProblemSign) throws -> ProblemAdvice {
        let advice = problemAdvice(for: sign)
        if let batch {
            context.insert(ProblemCheck(sign: sign, day: dayNumber, at: today, batch: batch))
            try context.save()
        }
        problemAlerts?.book(at: recheckDate(), sign: sign)
        return advice
    }

    /// Tomorrow at the alert hour.
    func recheckDate() -> Date {
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: today)) ?? today
        return calendar.date(bySettingHour: alertHour, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }

    private func earlierDaysPicked(_ sign: ProblemSign) -> Int {
        let startOfToday = calendar.startOfDay(for: today)
        let days = (batch?.problemChecks ?? [])
            .filter { $0.sign == sign.rawValue }
            .map { calendar.startOfDay(for: $0.at) }
            .filter { $0 < startOfToday }
        return Set(days).count
    }

    // MARK: - PPM helper (D3)

    /// The target ppm for the current phase. Nil where no nutrient is used.
    var ppmTarget: PPMTarget? {
        currentPhase.flatMap { PPMTarget.forPhase(id: $0.id) }
    }

    /// The PPM readings of the current batch, newest first.
    var ppmReadings: [PPMReading] {
        (batch?.ppmReadings ?? []).sorted { $0.at > $1.at }
    }

    /// Works out the advice with `PPMCalculator` and saves the reading. `addedML` is the ml of A
    /// (the same amount goes in B), or 0 when nothing is added. Returns nil without a batch or target.
    @discardableResult
    func recordPPM(reading: Int, liters: Double) throws -> PPMAdvice? {
        guard let batch, let target = ppmTarget else { return nil }
        let advice = PPMCalculator(reading: reading, liters: liters, target: target).advice
        var addedML = 0.0
        if case .add(let mlA, _) = advice {
            addedML = mlA
        }
        context.insert(PPMReading(ppm: reading, liters: liters, addedML: addedML, at: today, batch: batch))
        try context.save()
        return advice
    }

    // MARK: - Tools (shopping list, D9)

    /// Nil when the user has not answered for this tool yet.
    func toolChoice(_ toolID: String) -> ToolChoice? {
        guard let item = toolItems.first(where: { $0.toolID == toolID }) else { return nil }
        return item.owned ? .punya : .perluBeli
    }

    /// Saves "Punya" (`owned: true`) or "Perlu beli" for a tool. One `ToolItem` row per tool.
    func setTool(_ toolID: String, owned: Bool) throws {
        if let item = toolItems.first(where: { $0.toolID == toolID }) {
            item.owned = owned
        } else {
            let item = ToolItem(toolID: toolID, owned: owned)
            context.insert(item)
            toolItems.append(item)
        }
        try context.save()
    }

    /// True when every tool in `toolIDs` is "Punya". The Persiapan Alat phase ends then.
    func ownsAllTools(_ toolIDs: [String]) -> Bool {
        toolIDs.allSatisfy { toolChoice($0) == .punya }
    }

    // MARK: - Sprout check (B1, B2)

    /// What happens after an answer.
    enum SproutOutcome: Equatable {
        /// "Sudah muncul": Day 0 is set and Fase Semai has started.
        case started
        /// "Belum": the sprout check comes back at this time.
        case askAgain(Date)
        /// The third "Belum": open the "Tidak tumbuh" fix path.
        case notGrowing
    }

    /// The sprout answers saved for the current batch, oldest first.
    var sproutChecks: [SproutCheck] {
        (batch?.sproutChecks ?? []).sorted { $0.at < $1.at }
    }

    /// How many "Belum" answers the current batch has.
    var notYetCount: Int {
        sproutChecks.filter { $0.result == .notYet }.count
    }

    /// Books the first "Cek kecambahmu" alert, 24 hours from now. Call it when the dark rest starts.
    func bookFirstSproutCheck() {
        sproutAlerts?.book(at: dueDate())
    }

    /// Saves the answer. "Sudah muncul" sets Day 0 (`dayZero`, default today) and starts Fase Semai.
    /// "Belum" books the alert again for 24 hours later, up to three times.
    @discardableResult
    func answerSproutCheck(_ result: SproutResult, dayZero: Date? = nil) throws -> SproutOutcome {
        guard let batch else { return .notGrowing }
        context.insert(SproutCheck(at: today, result: result, batch: batch))
        try context.save()

        switch result {
        case .sprouted:
            sproutAlerts?.cancel()
            try setDayZero(dayZero ?? today)
            return .started
        case .notYet:
            if notYetCount >= SproutAlert.maxNotYet {
                sproutAlerts?.cancel()
                return .notGrowing
            }
            let due = dueDate()
            sproutAlerts?.book(at: due)
            return .askAgain(due)
        }
    }

    private func dueDate() -> Date {
        calendar.date(byAdding: .hour, value: SproutAlert.intervalHours, to: today) ?? today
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
        // A harvested batch stays current until "Panen lagi" or "Tanam baru" (item 6.5) starts the next one.
        return all.last { $0.status == .preparing || $0.status == .growing }
            ?? all.last { $0.status == .harvested || $0.status == .stopped }
    }
}
