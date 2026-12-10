import SwiftUI

struct MainView: View {
    @AppStorage("currentPhase") private var currentPhaseRaw: String = GrowPhase.persiapanAlat.rawValue
    @AppStorage("completedPhases") private var completedPhasesRaw: String = ""

    private var currentPhase: GrowPhase {
        GrowPhase(rawValue: currentPhaseRaw) ?? .persiapanAlat
    }

    private var completedPhases: Set<GrowPhase> {
        Set(completedPhasesRaw.split(separator: ",").compactMap { GrowPhase(rawValue: String($0)) })
    }

    @State private var navPath = NavigationPath()
    @State private var showReminder = false
    @State private var summaryPhase: GrowPhase?

    private func completePhase(_ phase: GrowPhase) {
        var phases = completedPhases
        phases.insert(phase)
        completedPhasesRaw = phases.map(\.rawValue).joined(separator: ",")
        if let index = GrowPhase.allCases.firstIndex(of: phase),
           index + 1 < GrowPhase.allCases.count {
            let nextPhase = GrowPhase.allCases[index + 1]
            currentPhaseRaw = nextPhase.rawValue
        }
        navPath = NavigationPath()
    }

    private func loadCheckedItems(for phase: GrowPhase) -> Set<UUID> {
        let items = phase.checklistItems
        let ids = Set(items.map { $0.id })

        var allChecked = Set<UUID>()

        let keys: [String]
        switch phase {
        case .persiapanAlat:
            keys = ["persiapanAlat_checkedItems"]
        case .persiapanBenih:
            keys = [
                "persiapanBenih_checkedRendamSatu",
                "persiapanBenih_checkedGelapSatu",
                "persiapanBenih_checkedGelapDua"
            ]
        case .faseSemai:
            keys = [
                "semai_checkedDayZero",
                "semai_checkedDayOneToSix",
                "semai_checkedDaySeven"
            ]
        case .faseTumbuh:
            keys = [
                "tumbuh_checkedDayZero",
                "tumbuh_checkedDaily"
            ]
        case .faseRimbun:
            keys = [
                "rimbun_checkedDayZero",
                "rimbun_checkedDaily"
            ]
        case .fasePanen:
            keys = [
                "panen_checkedDayZero",
                "panen_checkedDaily"
            ]
        }

        for key in keys {
            if let data = UserDefaults.standard.data(forKey: key),
               let decoded = try? JSONDecoder().decode([UUID].self, from: data) {
                allChecked.formUnion(decoded)
            }
        }

        return allChecked.intersection(ids)
    }

    var body: some View {
        NavigationStack(path: $navPath) {
            ZStack {
                VStack(spacing: 0) {

                    HStack {
                        Link(destination: URL(string: "https://bluga404.github.io/HiGrow-C03/privacy-policy/")!) {
                            Label("Privasi", systemImage: "hand.raised")
                                .font(.BodyMedium)
                                .foregroundColor(.NeutralPrimaryBlack)
                        }
                        .accessibilityLabel("Buka Kebijakan Privasi")
                        Spacer()
                        Button {
                            showReminder = true
                        } label: {
                            Image(systemName: "bell")
                                .font(.system(size: 24))
                                .foregroundColor(.NeutralPrimaryBlack)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)

                    Image("0_Mascot_HiGrow_add plant")
                        .resizable()
                        .scaledToFit()

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(currentPhase.displayName)
                                .foregroundStyle(Color.BrandPrimaryGreen)
                                .font(.DisplayLarge)
                            Spacer()
                        }
                        HStack {
                            Text("Ayo kerjakan task di fase ini!")
                                .foregroundStyle(Color.NeutralDisabledText)
                                .font(.BodyMedium)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Fase Tanam")
                                .foregroundStyle(Color.NeutralPrimaryBlack)
                                .font(.BodyLargeBold)
                            Spacer()
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)

                    ScrollView {
                        PhaseCardListView(
                            currentPhase: currentPhase,
                            completedPhases: completedPhases,
                            onCompletedPhaseTap: { phase in
                                summaryPhase = phase
                            }
                        )
                    }
                    .padding(.horizontal)
                }
            }
            .navigationDestination(for: GrowPhase.self) { phase in
                switch phase {
                case .persiapanAlat:
                    PersiapanAlatView(onComplete: { completePhase(.persiapanAlat) })
                case .persiapanBenih:
                    PersiapanBenihView(onComplete: { completePhase(.persiapanBenih) })
                case .faseSemai:
                    FaseSemaiView(onComplete: { completePhase(.faseSemai) })
                case .faseTumbuh:
                    FaseTumbuhView(onComplete: { completePhase(.faseTumbuh) })
                case .faseRimbun:
                    FaseRimbunView(onComplete: { completePhase(.faseRimbun) })
                case .fasePanen:
                    FasePanenView(onComplete: {
                        completedPhasesRaw = ""
                        currentPhaseRaw = GrowPhase.persiapanAlat.rawValue
                        navPath = NavigationPath()
                    })
                }
            }
            .sheet(isPresented: $showReminder) {
                ReminderModal(
                    title: "Atur Pengingat",
                    phase: currentPhase,
                    isPresented: $showReminder
                )
            }
            .sheet(item: $summaryPhase) { phase in
                NavigationStack {
                    PhaseSummaryView(
                        phase: phase,
                        checkedItems: loadCheckedItems(for: phase),
                        onDismiss: { summaryPhase = nil }
                    )
                }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
        }
        .onAppear {
            ReminderSyncManager.shared.syncAllPhases()
            if UserDefaults.standard.bool(forKey: "needsReminderCleanup") {
                CalendarManager.shared.cleanupOrphanedReminders()
                UserDefaults.standard.set(false, forKey: "needsReminderCleanup")
            }
        }
    }
}

#Preview {
    MainView()
}
