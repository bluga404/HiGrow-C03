import SwiftUI

struct MainView: View {
    @State private var currentPhase: GrowPhase = .persiapanAlat
    @State private var completedPhases: Set<GrowPhase> = []
    @State private var navPath = NavigationPath()
    @State private var showReminder = false

    private func completePhase(_ phase: GrowPhase) {
        completedPhases.insert(phase)
        if let index = GrowPhase.allCases.firstIndex(of: phase),
           index + 1 < GrowPhase.allCases.count {
            currentPhase = GrowPhase.allCases[index + 1]
        }
        navPath = NavigationPath()
    }

    var body: some View {
        NavigationStack(path: $navPath) {
            ZStack {
                VStack(spacing: 0) {

                    HStack {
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

                    Image(.mainMascot)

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
                            completedPhases: completedPhases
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
                        completedPhases = []
                        currentPhase = .persiapanAlat
                        navPath = NavigationPath()
                    })
                }
            }
            .sheet(isPresented: $showReminder) {
                ReminderModal(
                    title: "Atur Pengingat",
                    isPresented: $showReminder
                )
            }
        }
    }
}

#Preview {
    MainView()
}
