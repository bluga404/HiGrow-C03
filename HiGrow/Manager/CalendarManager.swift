import EventKit
import Foundation

class CalendarManager {
    static let shared = CalendarManager()

    static let sharedEventStore = EKEventStore()
    private var eventStore: EKEventStore { Self.sharedEventStore }

    private init() {}

    // MARK: - Permission

    func requestCalendarAccess(completion: @escaping (Bool) -> Void) {
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToEvents { granted, _ in
                if !granted {
                    print("Calendar access denied")
                }
                completion(granted)
            }
        } else {
            eventStore.requestAccess(to: .event) { granted, _ in
                if !granted {
                    print("Calendar access denied")
                }
                completion(granted)
            }
        }
    }

    func requestRemindersAccess(completion: @escaping (Bool) -> Void) {
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToReminders { granted, _ in
                if !granted {
                    print("Reminders access denied")
                }
                completion(granted)
            }
        } else {
            eventStore.requestAccess(to: .reminder) { granted, _ in
                if !granted {
                    print("Reminders access denied")
                }
                completion(granted)
            }
        }
    }

    // MARK: - Create Phase Schedule

    func createPhaseSchedule(phase: GrowPhase, startDate: Date) {
        guard phase != .persiapanAlat && phase != .persiapanBenih else { return }

        let calendar = Calendar.current
        let dayStartHour = 7
        let dayDuration: TimeInterval = 86400

        let (dayOffset, dayCount, displayName) = phaseInfo(for: phase)

        var eventIDs: [String] = []

        for dayIndex in 0..<dayCount {
            let dayNumber = dayOffset + dayIndex
            let eventStartDate = calendar.date(bySettingHour: dayStartHour, minute: 0, second: 0, of: startDate)!
            let eventDate = eventStartDate.addingTimeInterval(TimeInterval(dayIndex) * dayDuration)
            let eventEndDate = eventDate.addingTimeInterval(3600)

            let event = EKEvent(eventStore: eventStore)
            event.title = "Hari ke-\(dayNumber) \(displayName) - Ceklis Tugas"
            event.startDate = eventDate
            event.endDate = eventEndDate
            event.calendar = eventStore.defaultCalendarForNewEvents
            event.addAlarm(EKAlarm(relativeOffset: -1800))

            do {
                try eventStore.save(event, span: .thisEvent)
                if let eventIdentifier = event.eventIdentifier as String? {
                    eventIDs.append(eventIdentifier)
                }
            } catch {
                print("Failed to create calendar event: \(error.localizedDescription)")
            }
        }

        saveEventIDs(eventIDs, for: phase)
    }

    // MARK: - Create Reminders (Apple Reminders app)

    static let reminderMarker = "\n[HiGrow-C03]"

    func createRemindersForPhase(phase: GrowPhase, duration: TimeInterval) {
        let items = phase.dailyChecklistItems
        var reminderIDs: [String] = []
        var mapping: [String: String] = [:]

        let calendar = Calendar.current
        let now = Date()

        for item in items {
            let reminder = EKReminder(eventStore: eventStore)
            reminder.title = "[\(phase.displayName)] \(item.desc)"
            reminder.calendar = eventStore.defaultCalendarForNewReminders()
            reminder.notes = Self.reminderMarker

            let dueDate = now.addingTimeInterval(duration)
            let dueComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: dueDate)
            reminder.dueDateComponents = dueComponents
            reminder.addAlarm(EKAlarm(absoluteDate: dueDate))
            reminder.priority = 1

            do {
                try eventStore.save(reminder, commit: true)
                reminderIDs.append(reminder.calendarItemIdentifier)
                mapping[reminder.calendarItemIdentifier] = item.id.uuidString
            } catch {
                print("Failed to create reminder: \(error.localizedDescription)")
            }
        }

        saveReminderIDs(reminderIDs, for: phase)
        ReminderSyncManager.shared.saveMapping(mapping, for: phase)
    }

    // MARK: - Remove Phase Schedule

    func removePhaseSchedule(phase: GrowPhase) {
        let ids = loadEventIDs(for: phase)
        for id in ids {
            if let event = eventStore.event(withIdentifier: id) {
                do {
                    try eventStore.remove(event, span: .thisEvent)
                } catch {
                    print("Failed to remove calendar event: \(error.localizedDescription)")
                }
            }
        }
        saveEventIDs([], for: phase)
    }

    // MARK: - Helpers

    private func phaseInfo(for phase: GrowPhase) -> (dayOffset: Int, dayCount: Int, displayName: String) {
        switch phase {
        case .faseSemai:
            return (0, 8, "Fase Semai")
        case .faseTumbuh:
            return (8, 7, "Fase Tumbuh")
        case .faseRimbun:
            return (15, 7, "Fase Rimbun")
        case .fasePanen:
            return (22, 7, "Fase Panen")
        default:
            return (0, 0, "")
        }
    }

    private func storageKey(for phase: GrowPhase) -> String {
        "calendarEventIDs_\(phase.rawValue)"
    }

    private func saveEventIDs(_ ids: [String], for phase: GrowPhase) {
        UserDefaults.standard.set(ids, forKey: storageKey(for: phase))
    }

    private func loadEventIDs(for phase: GrowPhase) -> [String] {
        (UserDefaults.standard.array(forKey: storageKey(for: phase)) as? [String]) ?? []
    }

    // MARK: - Reminder Storage

    private func reminderStorageKey(for phase: GrowPhase) -> String {
        "reminderIDs_\(phase.rawValue)"
    }

    private func saveReminderIDs(_ ids: [String], for phase: GrowPhase) {
        UserDefaults.standard.set(ids, forKey: reminderStorageKey(for: phase))
    }

    func loadReminderIDs(for phase: GrowPhase) -> [String] {
        (UserDefaults.standard.array(forKey: reminderStorageKey(for: phase)) as? [String]) ?? []
    }

    func removeRemindersForPhase(phase: GrowPhase) {
        let ids = loadReminderIDs(for: phase)
        for id in ids {
            if let reminder = eventStore.calendarItem(withIdentifier: id) as? EKReminder {
                do {
                    try eventStore.remove(reminder, commit: true)
                } catch {
                    print("Failed to remove reminder: \(error.localizedDescription)")
                }
            }
        }
        saveReminderIDs([], for: phase)
    }

    // MARK: - HiGrow Reminder Cleanup

    func removeAllHiGrowReminders(completion: @escaping () -> Void = {}) {
        guard let calendar = eventStore.defaultCalendarForNewReminders() else {
            completion()
            return
        }

        let predicate = eventStore.predicateForReminders(in: [calendar])
        eventStore.fetchReminders(matching: predicate) { [weak self] reminders in
            guard let self = self else { completion(); return }
            let toDelete = reminders?.filter { $0.notes?.contains(Self.reminderMarker) == true } ?? []

            for reminder in toDelete {
                try? self.eventStore.remove(reminder, commit: false)
            }
            try? self.eventStore.commit()

            for phase in GrowPhase.allCases {
                self.saveReminderIDs([], for: phase)
                ReminderSyncManager.shared.saveMapping([:], for: phase)
            }

            DispatchQueue.main.async { completion() }
        }
    }

    func cleanupOrphanedReminders() {
        guard let calendar = eventStore.defaultCalendarForNewReminders() else { return }
        let predicate = eventStore.predicateForReminders(in: [calendar])
        eventStore.fetchReminders(matching: predicate) { [weak self] reminders in
            guard let self = self else { return }
            let orphaned = reminders?.filter { $0.notes?.contains(Self.reminderMarker) == true } ?? []
            guard !orphaned.isEmpty else { return }

            for reminder in orphaned {
                try? self.eventStore.remove(reminder, commit: false)
            }
            try? self.eventStore.commit()
        }
    }
}
