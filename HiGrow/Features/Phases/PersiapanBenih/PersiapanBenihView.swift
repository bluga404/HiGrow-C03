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

    private let rendamDuration: TimeInterval = 60 * 60
    private let tempatGelapDuration: TimeInterval = 24 * 60 * 60

    private let rendamAlert = "Rendam selesai. Tanam benih ke rockwool."
    private let tempatGelapAlert = "Cek kecambahmu"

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
                completionMessage: rendamAlert,
                onComplete: {
                    let defaults = UserDefaults.standard
                    defaults.set(PersiapanStep.tempatGelapPhaseOne.rawValue, forKey: "persiapanBenihStep")
                }
            )
            timerEndTime = Date().timeIntervalSince1970 + rendamDuration
            step = .rendamTimer
            persistedStep = step.rawValue
        case .tempatGelap:
            timerOriginalDuration = tempatGelapDuration
            TimerService.shared.startTimer(
                title: "Timer penyimpanan",
                duration: tempatGelapDuration,
                shouldEnableLiveActivity: false,
                completionMessage: tempatGelapAlert,
                onComplete: {
                    let defaults = UserDefaults.standard
                    defaults.set(PersiapanStep.tempatGelapPhaseTwo.rawValue, forKey: "persiapanBenihStep")
                }
            )
            timerEndTime = Date().timeIntervalSince1970 + tempatGelapDuration
            step = .tempatGelapTimer
            persistedStep = step.rawValue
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
            let expiredStep = PersiapanStep(rawValue: persistedStep) ?? step
            TimerService.shared.stopTimer()
            timerEndTime = 0
            timerOriginalDuration = 0
            switch expiredStep {
            case .rendamTimer:
                step = .tempatGelapPhaseOne
            case .tempatGelapTimer:
                step = .tempatGelapPhaseTwo
            default:
                break
            }
            persistedStep = step.rawValue
        } else {
            let remaining = timerEndTime - now
            let restoredStep = PersiapanStep(rawValue: persistedStep) ?? step
            if let existing = TimerService.shared.currentManager,
               existing.timer.remainingTime > 0 {
                existing.timer.remainingTime = remaining
                existing.start()
                step = restoredStep
                TimerService.scheduleCompletionNotification(
                    after: remaining,
                    message: restoredStep == .rendamTimer ? rendamAlert : tempatGelapAlert
                )
            } else {
                let title = restoredStep == .rendamTimer
                    ? "Timer Perendaman"
                    : "Timer penyimpanan"
                TimerService.shared.startTimer(
                    title: title,
                    duration: remaining,
                    shouldEnableLiveActivity: restoredStep == .rendamTimer,
                    completionMessage: restoredStep == .rendamTimer ? rendamAlert : tempatGelapAlert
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
            NotificationManager.shared.cancelLegacyFaseBenihReminder()
            restoreTimerState()
            checkedRendamSatu = checkedRendamSatu.intersection(rendamSatuIds)
            checkedGelapSatu = checkedGelapSatu.intersection(gelapSatuIds)
            checkedGelapDua = checkedGelapDua.intersection(gelapDuaIds)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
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
            ChecklistCardList(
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
            ChecklistCardList(
                items: Array(ChecklistData.persiapanBenih[4...7]),
                checkedItems: $checkedGelapSatu,
                style: .icon(symbolColor: Color.BrandPrimaryGreen)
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
            ChecklistCardList(
                items: Array(ChecklistData.persiapanBenih[8..<9]),
                checkedItems: $checkedGelapDua,
                style: .icon(symbolColor: Color.BrandPrimaryGreen)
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
