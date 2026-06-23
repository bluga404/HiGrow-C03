import SwiftUI

enum SemaiDay: Equatable {
    case dayZero
    case locked
    case dayOneToSix(Int)
    case daySeven
    case completed
}

struct FaseSemaiView: View {
    var onComplete: (() -> Void)?

    @AppStorage("semaiStartDate") private var startDate: Double = 0
    @AppStorage("semaiLastCompletedDay") private var lastCompletedDay: Int = -1
    @AppStorage("semaiTimerEndTime") private var timerEndTime: Double = 0

    @State private var currentDay: SemaiDay = .dayZero
    @State private var navDayTitle: String = ""
    @PersistedSet("semai_checkedDayZero") var checkedDayZero = Set<UUID>()
    @PersistedSet("semai_checkedDayOneToSix") var checkedDayOneToSix = Set<UUID>()
    @PersistedSet("semai_checkedDaySeven") var checkedDaySeven = Set<UUID>()
    @Environment(\.scenePhase) private var scenePhase
    @State private var timerManager: TimerManager?

    private var dayZeroIds: Set<UUID> { Set(ChecklistData.faseSemai[0...3].map { $0.id }) }
    private var dayOneToSixIds: Set<UUID> { Set(ChecklistData.faseSemai[4..<5].map { $0.id }) }
    private var daySevenIds: Set<UUID> { Set(ChecklistData.faseSemai[4...5].map { $0.id }) }

    private let dayOrdinals = ["", "Pertama", "Kedua", "Ketiga", "Keempat", "Kelima", "Keenam", "Ketujuh"]

    private let dayDuration: TimeInterval = 86400

    private var dayNumber: Int {
        guard startDate > 0 else { return 1 }
        let elapsed = Date().timeIntervalSince1970 - startDate
        return Int(elapsed / dayDuration) + 1
    }

    private var calculatedDay: Int {
        guard startDate > 0 else { return 0 }
        let elapsed = Date().timeIntervalSince1970 - startDate
        return Int(elapsed / dayDuration)
    }

    private var timeUntilNextDay: TimeInterval {
        guard startDate > 0 else { return dayDuration }
        let elapsed = Date().timeIntervalSince1970 - startDate
        let progress = elapsed.truncatingRemainder(dividingBy: dayDuration)
        return dayDuration - progress
    }

    private var totalChecked: Int {
        let dayZeroDone = checkedDayZero.count
        switch currentDay {
        case .dayZero:
            return dayZeroDone
        case .locked:
            if lastCompletedDay >= 7 {
                return dayZeroDone + 6 + checkedDaySeven.count
            }
            return dayZeroDone + lastCompletedDay
        case .dayOneToSix(let day):
            return dayZeroDone + (day - 1) + checkedDayOneToSix.count
        case .daySeven:
            return dayZeroDone + 6 + checkedDaySeven.count
        case .completed:
            return 12
        }
    }

    private func restoreState() {
        guard startDate > 0 else {
            currentDay = .dayZero
            updateNavTitle()
            return
        }

        if timerEndTime > 0 {
            let now = Date().timeIntervalSince1970
            if now >= timerEndTime {
                timerEndTime = 0
                advanceToNextDay()
                return
            } else {
                let remaining = timerEndTime - now
                let manager = TimerManager(
                    title: "Menuju hari berikutnya",
                    duration: dayDuration,
                    shouldEnableLiveActivity: false
                )
                manager.timer.remainingTime = remaining
                timerManager = manager
                currentDay = .locked
                manager.start()
                return
            }
        }

        let day = lastCompletedDay
        switch day {
        case -1, 0: currentDay = .dayZero
        case 1...6: currentDay = .dayOneToSix(day)
        case 7: currentDay = .daySeven
        default: currentDay = .completed
        }
        updateNavTitle()
    }

    private func startTimerAndLock() {
        let manager = TimerManager(
            title: "Menuju hari berikutnya",
            duration: dayDuration,
            shouldEnableLiveActivity: false
        )
        timerManager = manager
        timerEndTime = Date().timeIntervalSince1970 + dayDuration
        currentDay = .locked
        manager.start()
        CalendarManager.shared.createRemindersForPhase(phase: .faseSemai, duration: dayDuration)
    }

    private func advanceToNextDay() {
        timerManager = nil
        timerEndTime = 0
        let nextDay = lastCompletedDay + 1
        lastCompletedDay = nextDay

        if nextDay >= 8 {
            currentDay = .completed
            updateNavTitle()
            return
        }

        switch nextDay {
        case 0: currentDay = .dayZero
        case 1...6:
            checkedDayOneToSix = Set<UUID>()
            currentDay = .dayOneToSix(nextDay)
        case 7: currentDay = .daySeven
        default: break
        }
        updateNavTitle()
    }

    private func resetPhase() {
        startDate = 0
        lastCompletedDay = -1
        timerEndTime = 0
        currentDay = .dayZero
        checkedDayZero = Set<UUID>()
        checkedDayOneToSix = Set<UUID>()
        checkedDaySeven = Set<UUID>()
        timerManager = nil
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    Image(.mascotHiGrowSemai)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 240)

                    dayProgressView

                    phaseContent
                }
                .padding(.horizontal)
                .disabled(currentDay == .completed)
            }

            bottomButton
                .padding(.horizontal)
                .padding(.vertical, 16)
                .background(Color(.systemBackground))
        }
        .navigationTitle(navDayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            restoreState()
            updateNavTitle()
            checkedDayZero = checkedDayZero.intersection(dayZeroIds)
            checkedDayOneToSix = checkedDayOneToSix.intersection(dayOneToSixIds)
            checkedDaySeven = checkedDaySeven.intersection(daySevenIds)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                timerManager?.pause()
                if let manager = timerManager {
                    timerEndTime = Date().timeIntervalSince1970 + manager.timer.remainingTime
                }
            } else if newPhase == .active {
                restoreState()
                updateNavTitle()
                checkedDayZero = checkedDayZero.intersection(dayZeroIds)
                checkedDayOneToSix = checkedDayOneToSix.intersection(dayOneToSixIds)
                checkedDaySeven = checkedDaySeven.intersection(daySevenIds)
            }
        }
        .onChange(of: checkedDayZero) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .faseSemai)
            }
        }
        .onChange(of: checkedDayOneToSix) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .faseSemai)
            }
        }
        .onChange(of: checkedDaySeven) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .faseSemai)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: ReminderSyncManager.reminderSyncDidComplete)) { _ in
            checkedDayZero = checkedDayZero.intersection(dayZeroIds)
            checkedDayOneToSix = checkedDayOneToSix.intersection(dayOneToSixIds)
            checkedDaySeven = checkedDaySeven.intersection(daySevenIds)
        }
        .animation(.easeInOut, value: currentDay)
    }

    private var dayProgressView: some View {
        ProgressBarComponent(
            phaseProgress: PhaseProgress(
                phase: .faseSemai,
                totalItems: 12,
                checkedCount: totalChecked
            )
        )
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch currentDay {
        case .dayZero:
            VStack(alignment: .leading, spacing: 12) {
                SemaiDayZero(
                    items: Array(ChecklistData.faseSemai[0...3]),
                    checkedItems: $checkedDayZero
                )
            }

        case .locked:
            if let manager = timerManager {
                VStack(spacing: 16) {
                    Text("Menunggu hari berikutnya...")
                        .font(.headline)
                        .foregroundColor(Color.NeutralPrimaryBlack)

                    TimerComponent(manager: manager)
                        .onReceive(manager.$timer) { timer in
                            if !timer.isRunning && timer.remainingTime == 0 {
                                advanceToNextDay()
                            }
                        }
                }
            }

        case .dayOneToSix:
            VStack(alignment: .leading, spacing: 12) {
                SemaiDayOneToSix(
                    items: Array(ChecklistData.faseSemai[4..<5]),
                    checkedItems: $checkedDayOneToSix
                )
            }

        case .daySeven:
            VStack(alignment: .leading, spacing: 12) {
                SemaiDaySeven(
                    items: Array(ChecklistData.faseSemai[4...5]),
                    checkedItems: $checkedDaySeven
                )
            }

        case .completed:
            SemaiDaySeven(
                items: Array(ChecklistData.faseSemai[4...5]),
                checkedItems: $checkedDaySeven
            )
        }
    }

    @ViewBuilder
    private var bottomButton: some View {
        switch currentDay {
        case .dayZero:
            Button("Mulai Perjalanan!") {
                startDate = Date().timeIntervalSince1970
                lastCompletedDay = 1
                currentDay = .dayOneToSix(1)
                updateNavTitle()
            }
            .primaryButton(isEnabled: ChecklistData.faseSemai[0...3].allSatisfy { checkedDayZero.contains($0.id) })

        case .dayOneToSix(let day):
            Button("Lanjut ke Hari \(dayOrdinals[day + 1])") {
                lastCompletedDay = day
                startTimerAndLock()
            }
            .primaryButton(isEnabled: ChecklistData.faseSemai[4..<5].allSatisfy { checkedDayOneToSix.contains($0.id) })

        case .daySeven:
            Button("Lanjut Fase Tumbuh") {
                onComplete?()
            }
            .primaryButton(isEnabled: ChecklistData.faseSemai[4...5].allSatisfy { checkedDaySeven.contains($0.id) })

        case .locked:
            EmptyView()

        case .completed:
            Button("Lanjut ke Fase Tumbuh") {
                onComplete?()
            }
            .primaryButton()
        }
    }

    private func updateNavTitle() {
        switch currentDay {
        case .completed:
            navDayTitle = "Fase Semai Selesai"
        default:
            navDayTitle = "Hari ke - \(dayNumber)"
        }
    }
}

#Preview {
    FaseSemaiView()
}
