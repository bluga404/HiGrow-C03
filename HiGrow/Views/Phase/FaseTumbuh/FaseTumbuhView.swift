import SwiftUI

enum TumbuhDay: Equatable {
    case dayZero
    case locked
    case daily(Int)
    case completed
}

struct FaseTumbuhView: View {
    var onComplete: (() -> Void)?

    @AppStorage("semaiStartDate") private var semaiStartDate: Double = 0
    @AppStorage("tumbuhStartDate") private var startDate: Double = 0
    @AppStorage("tumbuhLastCompletedDay") private var lastCompletedDay: Int = -1
    @AppStorage("tumbuhTimerEndTime") private var timerEndTime: Double = 0

    @State private var currentDay: TumbuhDay = .dayZero
    @State private var navDayTitle: String = ""
    @PersistedSet("tumbuh_checkedDayZero") var checkedDayZero = Set<UUID>()
    @PersistedSet("tumbuh_checkedDaily") var checkedDaily = Set<UUID>()
    @Environment(\.scenePhase) private var scenePhase
    @State private var timerManager: TimerManager?

    private var dayZeroIds: Set<UUID> { Set(ChecklistData.faseTumbuh[0...2].map { $0.id }) }
    private var dailyIds: Set<UUID> { Set(ChecklistData.faseTumbuh[3...4].map { $0.id }) }

    private let dayOrdinals = ["", "Pertama", "Kedua", "Ketiga", "Keempat", "Kelima", "Keenam", "Ketujuh", "Kedelapan", "Kesembilan", "Kesepuluh", "Kesebelas", "Kedua Belas", "Ketiga Belas", "Keempat Belas"]

    private let dayDuration: TimeInterval = 86400

    private var dayNumber: Int {
        guard semaiStartDate > 0 else { return 1 }
        let elapsed = Date().timeIntervalSince1970 - semaiStartDate
        return Int(elapsed / dayDuration) + 1
    }

    private var totalChecked: Int {
        let dayZeroDone = checkedDayZero.count
        switch currentDay {
        case .dayZero:
            return dayZeroDone
        case .locked:
            if lastCompletedDay >= 6 {
                return dayZeroDone + 6 * 2 + checkedDaily.count
            }
            return dayZeroDone + lastCompletedDay * 2
        case .daily(let day):
            return dayZeroDone + (day - 1) * 2 + checkedDaily.count
        case .completed:
            return 15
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
        case 1...6: currentDay = .daily(day)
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
        CalendarManager.shared.createRemindersForPhase(phase: .faseTumbuh, duration: dayDuration)
    }

    private func advanceToNextDay() {
        timerManager = nil
        timerEndTime = 0
        let nextDay = lastCompletedDay + 1
        lastCompletedDay = nextDay

        switch nextDay {
        case 0: currentDay = .dayZero
        case 1...6:
            checkedDaily = Set<UUID>()
            currentDay = .daily(nextDay)
        default:
            currentDay = .completed
        }
        updateNavTitle()
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    Image(.mascotHiGrowTumbuh)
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
            checkedDaily = checkedDaily.intersection(dailyIds)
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
                checkedDaily = checkedDaily.intersection(dailyIds)
            }
        }
        .onChange(of: checkedDayZero) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .faseTumbuh)
            }
        }
        .onChange(of: checkedDaily) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .faseTumbuh)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: ReminderSyncManager.reminderSyncDidComplete)) { _ in
            checkedDayZero = checkedDayZero.intersection(dayZeroIds)
            checkedDaily = checkedDaily.intersection(dailyIds)
        }
        .animation(.easeInOut, value: currentDay)
    }

    private var dayProgressView: some View {
        ProgressBarComponent(
            phaseProgress: PhaseProgress(
                phase: .faseTumbuh,
                totalItems: 15,
                checkedCount: totalChecked
            )
        )
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch currentDay {
        case .dayZero:
            VStack(alignment: .leading, spacing: 12) {
                TumbuhSetup(
                    items: Array(ChecklistData.faseTumbuh[0...2]),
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

        case .daily:
            VStack(alignment: .leading, spacing: 12) {
                TumbuhDaily(
                    items: Array(ChecklistData.faseTumbuh[3...4]),
                    checkedItems: $checkedDaily
                )
            }

        case .completed:
            VStack(alignment: .leading, spacing: 12) {
                TumbuhDaily(
                    items: Array(ChecklistData.faseTumbuh[3...4]),
                    checkedItems: $checkedDaily
                )
            }
        }
    }

    @ViewBuilder
    private var bottomButton: some View {
        switch currentDay {
        case .dayZero:
            Button("Mulai Fase Tumbuh") {
                startDate = Date().timeIntervalSince1970
                lastCompletedDay = 1
                currentDay = .daily(1)
                updateNavTitle()
            }
            .primaryButton(isEnabled: ChecklistData.faseTumbuh[0...2].allSatisfy { checkedDayZero.contains($0.id) })

        case .daily(let day):
            if day == 6 {
                let allChecked = ChecklistData.faseTumbuh[3...4].allSatisfy { checkedDaily.contains($0.id) }
                if allChecked {
                    Button("Mulai Fase Rimbun") {
                        onComplete?()
                    }
                    .primaryButton()
                } else {
                    Button("Mulai Fase Rimbun") { }
                        .primaryButton(isEnabled: false)
                }
            } else {
                Button("Lanjut ke Hari \(dayOrdinals[day + 8])") {
                    lastCompletedDay = day
                    startTimerAndLock()
                }
                .primaryButton(isEnabled: ChecklistData.faseTumbuh[3...4].allSatisfy { checkedDaily.contains($0.id) })
            }

        case .locked:
            EmptyView()

        case .completed:
            Button("Lanjut ke Fase Rimbun") {
                onComplete?()
            }
            .primaryButton()
        }
    }

    private func updateNavTitle() {
        switch currentDay {
        case .completed:
            navDayTitle = "Fase Tumbuh Selesai"
        default:
            navDayTitle = "Hari ke - \(dayNumber)"
        }
    }
}

#Preview {
    FaseTumbuhView()
}
