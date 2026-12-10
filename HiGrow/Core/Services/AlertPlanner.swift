import Foundation

/// One local notification to book.
struct AlertBooking: Equatable {
    enum Kind: String, Equatable {
        case daily
        case evening
        /// After day 28: "Waktunya panen" (B4).
        case harvestNudge
    }

    let id: String
    let kind: Kind
    /// The plan day this alert is about.
    let day: Int
    let fireDate: Date
    let title: String
    let body: String
    /// Calendar parts of `fireDate`, ready for a calendar trigger.
    let trigger: DateComponents
}

/// The pure part of alert booking (B6). It builds the list; `AlertScheduler` sends it to iOS.
/// No UI, no storage, never reads the clock: `now` is passed in.
struct AlertPlanner {
    /// Alerts are booked for this many days.
    static let daysAhead = 14
    /// iOS keeps at most 64 pending local notifications. Stay under that.
    static let maxBookings = 64
    static let defaultHour = 7
    static let idPrefix = "higrow.alert."

    let plan: GrowPlan
    let dayZero: Date
    let now: Date
    let calendar: Calendar
    let checks: Set<TaskCheckKey>
    /// Hour of the daily alert (0 to 23). The minute is 0.
    let hour: Int

    init(plan: GrowPlan, dayZero: Date, now: Date, calendar: Calendar, checks: Set<TaskCheckKey> = [], hour: Int = AlertPlanner.defaultHour) {
        self.plan = plan
        self.dayZero = dayZero
        self.now = now
        self.calendar = calendar
        self.checks = checks
        self.hour = min(max(hour, 0), 23)
    }

    /// The evening alert goes one hour after the daily alert, but never before 19.00.
    var eveningHour: Int { min(23, max(19, hour + 1)) }

    var bookings: [AlertBooking] {
        let engine = DayEngine(plan: plan, dayZero: dayZero, today: now, calendar: calendar, checks: checks)
        let todayNumber = engine.dayNumber
        let startOfToday = calendar.startOfDay(for: now)

        var result: [AlertBooking] = []
        var dailyCount = 0
        var offset = 0
        // Walk forward until 14 daily alerts are booked. After day 28 the daily alert is the harvest nudge.
        while dailyCount < Self.daysAhead, offset < Self.daysAhead * 4 {
            let day = todayNumber + offset
            defer { offset += 1 }
            guard day >= 0,
                  let date = calendar.date(byAdding: .day, value: offset, to: startOfToday) else { continue }

            if day > DayEngine.lastDay {
                if let nudge = harvestNudgeBooking(day: day, date: date) {
                    result.append(nudge)
                    dailyCount += 1
                }
                continue
            }

            if let daily = dailyBooking(day: day, date: date, isToday: offset == 0) {
                result.append(daily)
                dailyCount += 1
            }
            if let evening = eveningBooking(day: day, date: date) {
                result.append(evening)
            }
        }

        let sorted = result.sorted { $0.fireDate < $1.fireDate }
        return Array(sorted.prefix(Self.maxBookings))
    }

    // MARK: - Daily

    private func dailyBooking(day: Int, date: Date, isToday: Bool) -> AlertBooking? {
        guard let fire = fireDate(on: date, hour: hour), fire > now else { return nil }
        let tasks = plan.tasks.filter { $0.days.contains(day) }
        guard !tasks.isEmpty else { return nil }
        // Today's alert is dropped once today's tasks are done.
        if isToday, tasks.allSatisfy({ isDone($0, day: day) }) { return nil }

        let first = tasks[0]
        let extra = tasks.count - 1
        var body = "Hari ke-\(day): \(first.text)"
        if extra > 0 {
            body += " (+\(extra) tugas lain)"
        }
        return AlertBooking(
            id: "\(Self.idPrefix)day.\(day)",
            kind: .daily,
            day: day,
            fireDate: fire,
            title: title(day: day),
            body: body,
            trigger: components(of: fire)
        )
    }

    // MARK: - Harvest nudge

    /// "Waktunya panen", every day after day 28. Waiting longer makes the stems tough.
    static let nudgeBody = String(localized: "Waktunya panen. Menunggu lebih lama membuat batang kangkung jadi keras.")

    private func harvestNudgeBooking(day: Int, date: Date) -> AlertBooking? {
        guard let fire = fireDate(on: date, hour: hour), fire > now else { return nil }
        return AlertBooking(
            id: "\(Self.idPrefix)nudge.\(day)",
            kind: .harvestNudge,
            day: day,
            fireDate: fire,
            title: title(day: DayEngine.lastDay),
            body: Self.nudgeBody,
            trigger: components(of: fire)
        )
    }

    // MARK: - Evening

    private func eveningBooking(day: Int, date: Date) -> AlertBooking? {
        guard let fire = fireDate(on: date, hour: eveningHour), fire > now else { return nil }
        let open = plan.tasks.filter { task in
            task.kind == .setup
                && task.days.upperBound >= 0
                && task.days.lowerBound <= day
                && !isDone(task, day: day)
        }
        guard let first = open.first else { return nil }

        var body = "Belum selesai: \(first.text)"
        if open.count > 1 {
            body += " (+\(open.count - 1) lainnya)"
        }
        return AlertBooking(
            id: "\(Self.idPrefix)evening.\(day)",
            kind: .evening,
            day: day,
            fireDate: fire,
            title: title(day: day),
            body: body,
            trigger: components(of: fire)
        )
    }

    // MARK: - Helpers

    /// Done as known now. Setup: any check. Daily: a check for that day.
    private func isDone(_ task: PlanTask, day: Int) -> Bool {
        switch task.kind {
        case .setup: return checks.contains { $0.taskID == task.id }
        case .daily: return checks.contains(TaskCheckKey(taskID: task.id, day: day))
        }
    }

    private func title(day: Int) -> String {
        let phase = plan.phases.first { $0.days.contains(day) }
        return "HiGrow - \(phase?.name ?? "Kangkung")"
    }

    private func fireDate(on date: Date, hour: Int) -> Date? {
        calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date)
    }

    private func components(of date: Date) -> DateComponents {
        calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
    }
}
