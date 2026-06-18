import EventKit
import Foundation

class CalendarManager {
    static let shared = CalendarManager()

    private let eventStore = EKEventStore()

    private init() {}

    // MARK: - Permission

    func requestAccess() {
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToEvents { granted, _ in
                if !granted {
                    print("Calendar access denied")
                }
            }
            eventStore.requestFullAccessToReminders { granted, _ in
                if !granted {
                    print("Reminders access denied")
                }
            }
        } else {
            eventStore.requestAccess(to: .event) { granted, _ in
                if !granted {
                    print("Calendar access denied")
                }
            }
            eventStore.requestAccess(to: .reminder) { granted, _ in
                if !granted {
                    print("Reminders access denied")
                }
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
}
