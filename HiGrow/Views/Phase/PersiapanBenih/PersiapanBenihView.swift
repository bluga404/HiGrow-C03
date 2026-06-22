import SwiftUI

enum PersiapanStep: String, CaseIterable {
    case rendamPhaseOne
    case rendamTimer
    case tempatGelapPhaseOne
    case tempatGelapTimer
    case tempatGelapPhaseTwo
    case completed
}

enum ConfirmationType {
    case rendam
    case tempatGelap
}

struct PersiapanBenihView: View {
    var onComplete: (() -> Void)?

    @State private var step: PersiapanStep = .rendamPhaseOne
    @AppStorage("persiapanBenihStep") private var persistedStep: String = PersiapanStep.rendamPhaseOne.rawValue
    @AppStorage("persiapanBenihTimerEndTime") private var timerEndTime: Double = 0
    @AppStorage("persiapanBenihTimerOriginalDuration") private var timerOriginalDuration: Double = 0
    @PersistedSet("persiapanBenih_checkedRendamSatu") var checkedRendamSatu = Set<UUID>()
    @PersistedSet("persiapanBenih_checkedGelapSatu") var checkedGelapSatu = Set<UUID>()
    @PersistedSet("persiapanBenih_checkedGelapDua") var checkedGelapDua = Set<UUID>()
    @Environment(\.scenePhase) private var scenePhase
    @State private var activeConfirmation: ConfirmationType?
    @ObservedObject private var timerService = TimerService.shared

    private var rendamSatuIds: Set<UUID> { Set(ChecklistData.persiapanBenih[0...3].map { $0.id }) }
    private var gelapSatuIds: Set<UUID> { Set(ChecklistData.persiapanBenih[4...7].map { $0.id }) }
    private var gelapDuaIds: Set<UUID> { Set(ChecklistData.persiapanBenih[8..<9].map { $0.id }) }

    private let rendamDuration: TimeInterval = 20
    private let tempatGelapDuration: TimeInterval = 20

    private var allCheckedItems: Set<UUID> {
        checkedRendamSatu.union(checkedGelapSatu).union(checkedGelapDua)
    }

    private var progress: PhaseProgress {
        PhaseProgress(phase: .persiapanBenih, checkedItems: allCheckedItems)
    }

    private func handleConfirmationAccept() {
        switch activeConfirmation {
        case .rendam:
            timerOriginalDuration = rendamDuration
            TimerService.shared.startTimer(
                title: "Timer Perendaman",
                duration: rendamDuration,
                onComplete: {
                    let defaults = UserDefaults.standard
                    defaults.set(0.0, forKey: "persiapanBenihTimerEndTime")
                    defaults.set(0.0, forKey: "persiapanBenihTimerOriginalDuration")
                    defaults.set(PersiapanStep.tempatGelapPhaseOne.rawValue, forKey: "persiapanBenihStep")
                }
            )
            timerEndTime = Date().timeIntervalSince1970 + rendamDuration
            step = .rendamTimer
            persistedStep = step.rawValue
            CalendarManager.shared.createRemindersForPhase(phase: .persiapanBenih, duration: rendamDuration)
        case .tempatGelap:
            timerOriginalDuration = tempatGelapDuration
            TimerService.shared.startTimer(
                title: "Timer penyimpanan",
                duration: tempatGelapDuration,
                shouldEnableLiveActivity: false,
                onComplete: {
                    let defaults = UserDefaults.standard
                    defaults.set(0.0, forKey: "persiapanBenihTimerEndTime")
                    defaults.set(0.0, forKey: "persiapanBenihTimerOriginalDuration")
                    defaults.set(PersiapanStep.tempatGelapPhaseTwo.rawValue, forKey: "persiapanBenihStep")
                }
            )
            timerEndTime = Date().timeIntervalSince1970 + tempatGelapDuration
            step = .tempatGelapTimer
            persistedStep = step.rawValue
            CalendarManager.shared.createRemindersForPhase(phase: .persiapanBenih, duration: tempatGelapDuration)
        case .none:
            break
        }
        activeConfirmation = nil
    }

    private func advanceFromTimer() {
        guard timerEndTime > 0 else { return }
        timerEndTime = 0
        timerOriginalDuration = 0
        switch step {
        case .rendamTimer:
            step = .tempatGelapPhaseOne
        case .tempatGelapTimer:
            step = .tempatGelapPhaseTwo
            NotificationManager.shared.scheduleFaseBenihReminder()
        default:
            break
        }
        persistedStep = step.rawValue
    }

    private func restoreTimerState() {
        guard timerEndTime > 0 else {
            if let restoredStep = PersiapanStep(rawValue: persistedStep) {
                step = restoredStep
            }
            return
        }

        let now = Date().timeIntervalSince1970
        if now >= timerEndTime {
            timerEndTime = 0
            timerOriginalDuration = 0
            let expiredStep = PersiapanStep(rawValue: persistedStep) ?? step
            switch expiredStep {
            case .rendamTimer:
                step = .tempatGelapPhaseOne
            case .tempatGelapTimer:
                step = .tempatGelapPhaseTwo
                NotificationManager.shared.scheduleFaseBenihReminder()
            default:
                break
            }
            persistedStep = step.rawValue
            TimerService.shared.stopTimer()
        } else {
            let remaining = timerEndTime - now
            let restoredStep = PersiapanStep(rawValue: persistedStep) ?? step
            let originalDuration = timerOriginalDuration > 0 ? timerOriginalDuration : remaining

            if let existing = TimerService.shared.currentManager,
               existing.timer.remainingTime > 0 {
                existing.timer.remainingTime = remaining
                existing.start()
                step = restoredStep
            } else {
                let title = restoredStep == .rendamTimer
                    ? "Perendaman Benih akan berlangsung selama 1 jam"
                    : "Simpan benih di tempat gelap selama 24 jam"
                TimerService.shared.startTimer(
                    title: title,
                    duration: originalDuration,
                    shouldEnableLiveActivity: restoredStep == .rendamTimer
                )
                if let mgr = TimerService.shared.currentManager {
                    mgr.timer.remainingTime = remaining
                }
                step = restoredStep
            }
        }
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 16) {
                        if step == .rendamPhaseOne || step == .rendamTimer {
                            Image(._0MascotHiGrowFasePersiapan)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 240)
                        }
                        else {
                            Image(.mascotHiGrowBenih2)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 240)
                        }

                        ProgressBarComponent(phaseProgress: progress)
                        phaseContent
                    }
                }
                bottomButton
            }.padding(.horizontal)

            confirmationOverlay
        }
        .animation(.easeInOut, value: step)
        .onAppear {
            restoreTimerState()
            checkedRendamSatu = checkedRendamSatu.intersection(rendamSatuIds)
            checkedGelapSatu = checkedGelapSatu.intersection(gelapSatuIds)
            checkedGelapDua = checkedGelapDua.intersection(gelapDuaIds)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                timerService.pauseTimer()
                if let manager = timerService.currentManager {
                    timerEndTime = Date().timeIntervalSince1970 + manager.timer.remainingTime
                }
            } else if newPhase == .active {
                restoreTimerState()
                checkedRendamSatu = checkedRendamSatu.intersection(rendamSatuIds)
                checkedGelapSatu = checkedGelapSatu.intersection(gelapSatuIds)
                checkedGelapDua = checkedGelapDua.intersection(gelapDuaIds)
            }
        }
        .onChange(of: checkedRendamSatu) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .persiapanBenih)
            }
        }
        .onChange(of: checkedGelapSatu) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .persiapanBenih)
            }
        }
        .onChange(of: checkedGelapDua) { oldValue, newValue in
            if !ReminderSyncManager.shared.isSyncing {
                ReminderSyncManager.shared.syncToReminders(phase: .persiapanBenih)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: ReminderSyncManager.reminderSyncDidComplete)) { _ in
            checkedRendamSatu = checkedRendamSatu.intersection(rendamSatuIds)
            checkedGelapSatu = checkedGelapSatu.intersection(gelapSatuIds)
            checkedGelapDua = checkedGelapDua.intersection(gelapDuaIds)
        }
        .onReceive(NotificationCenter.default.publisher(for: .timerDidComplete)) { _ in
            advanceFromTimer()
        }
        .onReceive(NotificationCenter.default.publisher(for: .higrowTimerStop)) { _ in
            TimerService.shared.stopTimer()
            timerEndTime = 0
            timerOriginalDuration = 0
            let currentStep = PersiapanStep(rawValue: persistedStep) ?? .rendamPhaseOne
            let fallback: PersiapanStep
            switch currentStep {
            case .tempatGelapTimer, .tempatGelapPhaseOne, .tempatGelapPhaseTwo:
                fallback = .tempatGelapPhaseOne
            case .rendamTimer:
                fallback = .rendamPhaseOne
            default:
                fallback = .rendamPhaseOne
            }
            persistedStep = fallback.rawValue
            step = fallback
        }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch step {
        case .rendamPhaseOne:
            CardRendamPhaseOne(
                items: Array(ChecklistData.persiapanBenih[0...3]),
                checkedItems: $checkedRendamSatu
            )
            
        
        case .rendamTimer:
            if let manager = timerService.currentManager {
                TimerComponent(manager: manager)
                    .onReceive(manager.$timer) { timer in
                        if !timer.isRunning && timer.remainingTime == 0 {
                            advanceFromTimer()
                        }
                    }

                TipCardComponent(
                    tip: TipCardModel(
                        title: "Sembari Menunggu",
                        subtitle: "Yang bisa kamu lakukan",
                        description: "Bagi rockwool menjadi kotak-kotak kecil berukuran +-2x2 cm sebagai media tanam benih-benih nantinya",
                        imageName: "rockwool"
                    )
                )
            }
            
        case .tempatGelapPhaseOne:
            CardTempatGelapPhaseOne(
                items: Array(ChecklistData.persiapanBenih[4...7]),
                checkedItems: $checkedGelapSatu
            )
        case .tempatGelapTimer:
            if let manager = timerService.currentManager {
                TimerComponent(manager: manager)
                    .onReceive(manager.$timer) { timer in
                        if !timer.isRunning && timer.remainingTime == 0 {
                            advanceFromTimer()
                        }
                    }
                
                TipCardComponent(
                    tip: TipCardModel(
                        title: "Sembari Menunggu",
                        subtitle: "Yang bisa kamu lakukan",
                        description: "Sambil nunggu timer selesai, yuk cari spot yang pas buat tanamanmu nanti. Pilih tempat yang teduh (nggak kena matahari langsung), tapi tetap terang, contohnya di dekat jendela atau teras rumah kamu!",
                        imageName: "vege"
                    )
                )
            }
        case .tempatGelapPhaseTwo:
            CardTempatGelapPhaseTwo(
                items: Array(ChecklistData.persiapanBenih[8..<9]),
                checkedItems: $checkedGelapDua
            )
        case .completed:
            EmptyView()
        }
    }

    @ViewBuilder
    private var bottomButton: some View {
        switch step {
        case .rendamPhaseOne:
            let allChecked = ChecklistData.persiapanBenih[0...2].allSatisfy { checkedRendamSatu.contains($0.id) }
            Button("Mulai Rendam") {
                activeConfirmation = .rendam
            }
            .primaryButton(isEnabled: allChecked)


        case .tempatGelapPhaseOne:
            let allChecked = ChecklistData.persiapanBenih[4...7].allSatisfy { checkedGelapSatu.contains($0.id) }
            Button("Mulai Timer") {
                activeConfirmation = .tempatGelap
            }
            .primaryButton(isEnabled: allChecked)

        case .tempatGelapPhaseTwo:
            let allChecked = ChecklistData.persiapanBenih[8..<9].allSatisfy { checkedGelapDua.contains($0.id) }
            if allChecked {
                Button("Selanjutnya") {
                    onComplete?()
                }
                .primaryButton()
            } else {
                Button("Selanjutnya") { }
                    .primaryButton(isEnabled: false)
            }

        case .rendamTimer, .tempatGelapTimer, .completed:
            EmptyView()
        }
    }

    @ViewBuilder
    private var confirmationOverlay: some View {
        if let confirmation = activeConfirmation {
            switch confirmation {
            case .rendam:
                ConfirmationAlert(
                    title: "Mulai Perendaman?",
                    message: "Benih akan direndam selama 1 jam. Pastikan benih sudah masuk ke wadah air.",
                    acceptText: "Mulai",
                    declineText: "Cek Lagi",
                    onAccept: { handleConfirmationAccept() },
                    onDecline: { activeConfirmation = nil }
                )
            case .tempatGelap:
                ConfirmationAlert(
                    title: "Simpan di tempat gelap?",
                    message: "Benih akan disimpan di tempat gelap selama 24 jam tanpa cahaya.",
                    acceptText: "Mulai",
                    declineText: "Cek Lagi",
                    onAccept: { handleConfirmationAccept() },
                    onDecline: { activeConfirmation = nil }
                )
            }
        }
    }
}

#Preview {
    PersiapanBenihView()
}
