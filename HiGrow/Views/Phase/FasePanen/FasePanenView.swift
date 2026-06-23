import SwiftUI

enum PanenDay: Equatable {
    case dayZero
    case locked
    case daily(Int)
    case completed
}

struct FasePanenView: View {
    var onComplete: (() -> Void)?

    @AppStorage("semaiStartDate") private var semaiStartDate: Double = 0
    @AppStorage("semaiLastCompletedDay") private var semaiLastDay: Int = -1
    @AppStorage("tumbuhStartDate") private var tumbuhStartDate: Double = 0
    @AppStorage("tumbuhLastCompletedDay") private var tumbuhLastDay: Int = -1
    @AppStorage("rimbunStartDate") private var rimbunStartDate: Double = 0
    @AppStorage("rimbunLastCompletedDay") private var rimbunLastDay: Int = -1

    @AppStorage("panenStartDate") private var startDate: Double = 0
    @AppStorage("panenLastCompletedDay") private var lastCompletedDay: Int = -1
    @AppStorage("panenTimerEndTime") private var timerEndTime: Double = 0

    @PersistedSet("panen_checkedDayZero") var checkedDayZero = Set<UUID>()
    @PersistedSet("panen_checkedDaily") var checkedDaily = Set<UUID>()

    @State private var currentDay: PanenDay = .dayZero
    @Environment(\.scenePhase) private var scenePhase
    @State private var timerManager: TimerManager?
    @State private var navDayTitle: String = ""

    private var dayZeroIds: Set<UUID> { Set(ChecklistData.fasePanen[0...2].map { $0.id }) }
    private var dailyIds: Set<UUID> {
        if case .daily(let day) = currentDay, day == 6 {
            return Set(ChecklistData.fasePanen[4...5].map { $0.id })
        }
        return Set(ChecklistData.fasePanen[3..<4].map { $0.id })
    }

    private let dayOrdinals = ["", "Pertama", "Kedua", "Ketiga", "Keempat", "Kelima", "Keenam", "Ketujuh", "Kedelapan", "Kesembilan", "Kesepuluh", "Kesebelas", "Kedua Belas", "Ketiga Belas", "Keempat Belas", "Kelima Belas", "Keenam Belas", "Ketujuh Belas", "Kedelapan Belas", "Kesembilan Belas", "Kedua Puluh", "Kedua Puluh Satu", "Kedua Puluh Dua", "Kedua Puluh Tiga", "Kedua Puluh Empat", "Kedua Puluh Lima", "Kedua Puluh Enam", "Kedua Puluh Tujuh", "Kedua Puluh Delapan"]

    private let dayDuration: TimeInterval = 10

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
            return dayZeroDone + lastCompletedDay * 1
        case .daily(let day):
            return dayZeroDone + (day - 1) * 1 + checkedDaily.count
        case .completed:
            return 10
        }
    }

    private var totalDays: Int {
        guard semaiStartDate > 0 else { return 0 }
        let elapsed = Date().timeIntervalSince1970 - semaiStartDate
        return Int(elapsed / 86400) + 1
    }

    private var harvestDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: Date())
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
        CalendarManager.shared.createRemindersForPhase(phase: .fasePanen, duration: dayDuration)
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
        default: break
        }
        updateNavTitle()
    }

    private func clearPersistedSet(_ key: String) {
        UserDefaults.standard.removeObject(forKey: key)
    }

    private func resetAllPhases() {
        startDate = 0
        lastCompletedDay = -1
        timerEndTime = 0
        semaiStartDate = 0
        semaiLastDay = -1
        tumbuhStartDate = 0
        tumbuhLastDay = -1
        rimbunStartDate = 0
        rimbunLastDay = -1

        clearPersistedSet("persiapanAlat_checkedItems")
        clearPersistedSet("persiapanBenih_checkedRendamSatu")
        clearPersistedSet("persiapanBenih_checkedRendamDua")
        clearPersistedSet("persiapanBenih_checkedGelapSatu")
        clearPersistedSet("persiapanBenih_checkedGelapDua")
        clearPersistedSet("semai_checkedDayZero")
        clearPersistedSet("semai_checkedDayOneToSix")
        clearPersistedSet("semai_checkedDaySeven")
        clearPersistedSet("tumbuh_checkedDayZero")
        clearPersistedSet("tumbuh_checkedDaily")
        clearPersistedSet("rimbun_checkedDayZero")
        clearPersistedSet("rimbun_checkedDaily")
        clearPersistedSet("panen_checkedDayZero")
        clearPersistedSet("panen_checkedDaily")
        clearPersistedSet("semaiTimerEndTime")
        clearPersistedSet("tumbuhTimerEndTime")
        clearPersistedSet("rimbunTimerEndTime")
        clearPersistedSet("panenTimerEndTime")
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    Image(currentDay == .completed ? "mascot-finished" : "mascot-panen")
                        .resizable()
                        .scaledToFit()

                    if currentDay != .completed {
                        dayProgressView
                    }

                    phaseContent

                    bottomButton
                        .padding(.vertical, 8)
                }
                .padding(.horizontal)
                .disabled(currentDay == .completed)
            }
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
                ReminderSyncManager.shared.syncToReminders(phase: .fasePanen)
            }
        }
        .onChange(of: checkedDaily) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .fasePanen)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: ReminderSyncManager.reminderSyncDidComplete)) { _ in
            checkedDayZero = checkedDayZero.intersection(dayZeroIds)
            checkedDaily = checkedDaily.intersection(dailyIds)
        }
        .animation(.easeInOut, value: currentDay)
    }

    private func updateNavTitle() {
        switch currentDay {
        case .completed:
            navDayTitle = "Panen Selesai"
        default:
            navDayTitle = "Hari ke - \(dayNumber)"
        }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch currentDay {
        case .dayZero:
            PanenDayTwentyTwo(
                items: Array(ChecklistData.fasePanen[0...2]),
                checkedItems: $checkedDayZero
            )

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

        case .daily(let day):
            if day == 6 {
                PanenDayTwentyThreeToTwentyEight(
                    items: Array(ChecklistData.fasePanen[4...5]),
                    checkedItems: $checkedDaily
                )
            } else {
                PanenDayTwentyThreeToTwentyEight(
                    items: Array(ChecklistData.fasePanen[3..<4]),
                    checkedItems: $checkedDaily
                )
            }
            
            TipCardComponent(
                tip: TipCardModel(
                    title: "Waktu Panen",
                    subtitle: "Kamu Bisa Memanen Mulai Hari Ini",
                    description: "Pada fase ini, kangkung sudah dapat dipanen, namun jika ingin dipanen pada hari ke 28 tidak masalah",
                    imageName: "panen"
                )
            )

        case .completed:
            
            Text("Panen Berhasil!")
                .font(.DisplayLarge)
                .foregroundColor(Color.NeutralPrimaryBlack)

            Text("Tanamanmu sudah dipanen nikmati hasil kebunmu!")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 0) {
                Text("Ringkasan Panen")
                    .font(.BodyLargeBold)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                    .padding(.bottom, 12)

                VStack(spacing: 0) {
                    summaryRow(label: "Total Hari Tanam", value: "\(totalDays) Hari")

                    Divider()
                        .background(Color.gray.opacity(0.2))
                        .padding(.horizontal, 16)

                    summaryRow(label: "Tanggal Panen", value: harvestDate)
                }
                .cardDisplay()
            }
        }
    }

    @ViewBuilder
    private var bottomButton: some View {
        switch currentDay {
        case .dayZero:
            Button("Mulai Fase Panen") {
                startDate = Date().timeIntervalSince1970
                lastCompletedDay = 1
                currentDay = .daily(1)
                updateNavTitle()
            }
            .primaryButton(isEnabled: ChecklistData.fasePanen[0...2].allSatisfy { checkedDayZero.contains($0.id) })

        case .daily(let day):
            if day == 6 {
                Button("Mulai Panen") {
                    lastCompletedDay = 7
                    currentDay = .completed
                    updateNavTitle()
                }
                .acceptButton()
            } else {
                VStack(spacing: 8) {
                    Button("Lanjut ke Hari \(dayOrdinals[day + 22])") {
                        lastCompletedDay = day
                        startTimerAndLock()
                    }
                    .primaryButton(isEnabled: ChecklistData.fasePanen[3..<4].allSatisfy { checkedDaily.contains($0.id) })
                    
                    Button("Mulai Panen") {
                        lastCompletedDay = 6
                        currentDay = .daily(6)
                        checkedDaily = Set<UUID>()  
                        updateNavTitle()
                    }
                    .acceptButton()
                }
            }

        case .locked:
            EmptyView()

        case .completed:
            Button("Mulai Siklus Baru") {
                resetAllPhases()
                onComplete?()
            }
            .acceptButton()
        }
    }

    private var dayProgressView: some View {
        ProgressBarComponent(
            phaseProgress: PhaseProgress(
                phase: .fasePanen,
                totalItems: 10,
                checkedCount: totalChecked
            )
        )
    }

    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)

            Spacer()

            Text(value)
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.NeutralPrimaryBlack)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    FasePanenView()
}
