import EventKit
import Foundation

final class ReminderSyncManager {
    static let shared = ReminderSyncManager()

    static let reminderSyncDidComplete = Notification.Name("reminderSyncDidComplete")

    private let eventStore: EKEventStore = CalendarManager.sharedEventStore
    private var syncDebounceWorkItem: DispatchWorkItem?
    private(set) var isSyncing = false

    private init() {
        startObserving()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Public

    func syncAllPhases() {
        syncFromReminders()
        for phase in GrowPhase.allCases {
            syncToReminders(phase: phase)
        }
    }

    // MARK: - Observing

    private func startObserving() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(storeChanged),
            name: .EKEventStoreChanged,
            object: nil
        )
    }

    @objc private func storeChanged() {
        guard !isSyncing else { return }
        syncDebounceWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.syncAllPhases() }
        syncDebounceWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: work)
    }

    // MARK: - Reminders → App

    func syncFromReminders() {
        guard !isSyncing else { return }
        isSyncing = true
        defer {
            isSyncing = false
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: Self.reminderSyncDidComplete, object: nil)
            }
        }

        for phase in GrowPhase.allCases {
            syncFromReminders(phase: phase)
        }
    }

    private func syncFromReminders(phase: GrowPhase) {
        let allChecked = loadAllChecked(for: phase)
        let reminderIDs = CalendarManager.shared.loadReminderIDs(for: phase)

        var completedIDs = Set<UUID>()

        for id in reminderIDs {
            guard let reminder = eventStore.calendarItem(withIdentifier: id) as? EKReminder else { continue }
            guard let reminderUUID = uuidFromMapping(phase: phase, reminderID: id) else { continue }

            if reminder.isCompleted {
                completedIDs.insert(reminderUUID)
            }
        }

        var newChecked = allChecked.union(completedIDs)

        storeAllChecked(newChecked, for: phase)
    }

    // MARK: - App → Reminders

    func syncToReminders(phase: GrowPhase) {
        guard !isSyncing else { return }
        let allChecked = loadAllChecked(for: phase)
        let reminderIDs = CalendarManager.shared.loadReminderIDs(for: phase)

        for id in reminderIDs {
            guard let reminder = eventStore.calendarItem(withIdentifier: id) as? EKReminder else { continue }
            guard let reminderUUID = uuidFromMapping(phase: phase, reminderID: id) else { continue }

            let shouldBeCompleted = allChecked.contains(reminderUUID)

            if reminder.isCompleted != shouldBeCompleted {
                reminder.isCompleted = shouldBeCompleted
                do {
                    try eventStore.save(reminder, commit: true)
                } catch {
                    print("Failed to update reminder: \(error.localizedDescription)")
                }
            }
        }
    }

    // MARK: - Checked Storage

    private func loadAllChecked(for phase: GrowPhase) -> Set<UUID> {
        let keys = storageKeys(for: phase)
        var allChecked = Set<UUID>()
        let validIDs = Set(phase.checklistItems.map { $0.id })

        for key in keys {
            if let data = UserDefaults.standard.data(forKey: key),
               let decoded = try? JSONDecoder().decode([UUID].self, from: data) {
                allChecked.formUnion(decoded)
            }
        }

        return allChecked.intersection(validIDs)
    }

    private func storeAllChecked(_ checked: Set<UUID>, for phase: GrowPhase) {
        let keys = storageKeys(for: phase)
        let distributed = distributeCheckedIDs(checked, phase: phase, keys: keys)

        for (key, value) in distributed {
            if let data = try? JSONEncoder().encode(Array(value)) {
                UserDefaults.standard.set(data, forKey: key)
            }
        }
    }

    private func storageKeys(for phase: GrowPhase) -> [String] {
        switch phase {
        case .persiapanAlat:
            return ["persiapanAlat_checkedItems"]
        case .persiapanBenih:
            return [
                "persiapanBenih_checkedRendamSatu",
                "persiapanBenih_checkedRendamDua",
                "persiapanBenih_checkedGelapSatu",
                "persiapanBenih_checkedGelapDua"
            ]
        case .faseSemai:
            return [
                "semai_checkedDayZero",
                "semai_checkedDayOneToSix",
                "semai_checkedDaySeven"
            ]
        case .faseTumbuh:
            return [
                "tumbuh_checkedDayZero",
                "tumbuh_checkedDaily"
            ]
        case .faseRimbun:
            return [
                "rimbun_checkedDayZero",
                "rimbun_checkedDaily"
            ]
        case .fasePanen:
            return [
                "panen_checkedDayZero",
                "panen_checkedDaily"
            ]
        }
    }

    private func distributeCheckedIDs(_ checked: Set<UUID>, phase: GrowPhase, keys: [String]) -> [String: Set<UUID>] {
        var result: [String: Set<UUID>] = [:]
        let totalItems = phase.checklistItems.count

        switch keys.count {
        case 1:
            result[keys[0]] = checked

        case 2:
            let mid = totalItems / 2
            let range0 = 0..<mid
            let range1 = mid..<totalItems

            var set0 = Set<UUID>()
            var set1 = Set<UUID>()

            for uuid in checked {
                if let index = phaseIndexForUUID(uuid, phase: phaseForKeys(keys)) {
                    if range0.contains(index) { set0.insert(uuid) }
                    else if range1.contains(index) { set1.insert(uuid) }
                }
            }
            result[keys[0]] = set0
            result[keys[1]] = set1

        case 3:
            let range0 = 0..<4
            let range1 = 4..<5
            let range2 = 5..<6

            var set0 = Set<UUID>()
            var set1 = Set<UUID>()
            var set2 = Set<UUID>()

            for uuid in checked {
                if let index = phaseIndexForUUID(uuid, phase: phaseForKeys(keys)) {
                    if range0.contains(index) { set0.insert(uuid) }
                    if range1.contains(index) { set1.insert(uuid) }
                    if range2.contains(index) { set2.insert(uuid) }
                }
            }
            result[keys[0]] = set0
            result[keys[1]] = set1
            result[keys[2]] = set2

        case 4:
            let r0 = 0...2
            let r1 = 3...3
            let r2 = 4...7
            let r3 = 8...8

            var s0 = Set<UUID>()
            var s1 = Set<UUID>()
            var s2 = Set<UUID>()
            var s3 = Set<UUID>()

            for uuid in checked {
                if let index = phaseIndexForUUID(uuid, phase: phaseForKeys(keys)) {
                    if r0.contains(index) { s0.insert(uuid) }
                    if r1.contains(index) { s1.insert(uuid) }
                    if r2.contains(index) { s2.insert(uuid) }
                    if r3.contains(index) { s3.insert(uuid) }
                }
            }
            result[keys[0]] = s0
            result[keys[1]] = s1
            result[keys[2]] = s2
            result[keys[3]] = s3

        default:
            for key in keys {
                result[key] = checked
            }
        }

        return result
    }

    private func phaseIndexForUUID(_ uuid: UUID, phase: GrowPhase) -> Int? {
        let items = phase.checklistItems
        for (index, item) in items.enumerated() where item.id == uuid {
            return index
        }
        return nil
    }

    // MARK: - Phase Lookup

    private func phaseForKeys(_ keys: [String]) -> GrowPhase {
        let key = keys[0]
        if key.hasPrefix("persiapanAlat") { return .persiapanAlat }
        if key.hasPrefix("persiapanBenih") { return .persiapanBenih }
        if key.hasPrefix("semai") { return .faseSemai }
        if key.hasPrefix("tumbuh") { return .faseTumbuh }
        if key.hasPrefix("rimbun") { return .faseRimbun }
        if key.hasPrefix("panen") { return .fasePanen }
        return .persiapanAlat
    }

    // MARK: - UUID Mapping

    func saveMapping(_ mapping: [String: String], for phase: GrowPhase) {
        let key = "reminderUUIDMapping_\(phase.rawValue)"
        UserDefaults.standard.set(mapping, forKey: key)
    }

    private func loadMapping(for phase: GrowPhase) -> [String: String] {
        let key = "reminderUUIDMapping_\(phase.rawValue)"
        return (UserDefaults.standard.dictionary(forKey: key) as? [String: String]) ?? [:]
    }

    private func uuidFromMapping(phase: GrowPhase, reminderID: String) -> UUID? {
        let mapping = loadMapping(for: phase)
        guard let uuidString = mapping[reminderID] else { return nil }
        return UUID(uuidString: uuidString)
    }
}
