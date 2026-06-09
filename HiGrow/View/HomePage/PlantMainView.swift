import SwiftUI

struct PlantMainView: View {
    let plantName: String
    @State private var currentPhase = 0
    @State private var selectedDetail: DetailScreen?

    private let phases = GrowPhase.allCases

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                plantHeader
                ProgressCardView(
                    currentPhase: $currentPhase,
                    phases: phases,
                    onViewDetail: {
                        selectedDetail = detailScreen(for: phases[currentPhase])
                    }
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
                statCards
            }
            .padding(.bottom, 24)
        }
        .background(Color.NeutralDisabledBackground.opacity(0.3))
        .navigationDestination(item: $selectedDetail) { screen in
            switch screen {
            case .fasePersiapanAlat:
                FasePersiapanAlatView(plantName: plantName)
            case .fasePersiapanBenih1:
                FasePersiapanBenih1View(plantName: plantName)
            case .fasePersiapanBenih2:
                FasePersiapanBenih2View(plantName: plantName)
            case .fasePersiapanBenih3:
                FasePersiapanBenih3View(plantName: plantName)
            case .fasePersiapanBenih4:
                FasePersiapanBenih4View(plantName: plantName)
            case .faseSemai:
                FaseSemaiView(plantName: plantName)
            case .faseTumbuh:
                FaseTumbuhView(plantName: plantName)
            case .faseRimbun:
                FaseRimbunView(plantName: plantName)
            case .fasePanen:
                FasePanenView(plantName: plantName)
            }
        }
    }

    private func detailScreen(for phase: GrowPhase) -> DetailScreen {
        switch phase {
        case .persiapanAlat:
            return .fasePersiapanAlat
        case .persiapanBenih:
            return .fasePersiapanBenih1
        case .faseSemai:
            return .faseSemai
        case .faseTumbuh:
            return .faseTumbuh
        case .faseRimbun:
            return .faseRimbun
        case .fasePanen:
            return .fasePanen
        }
    }

    private var plantHeader: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Tanaman Aktif")
                    .font(.BodyMedium)
                    .foregroundStyle(Color.NeutralDisabledText)

                Text(plantName)
                    .font(.DisplayLarge)
                    .foregroundStyle(Color.NeutralPrimaryBlack)

                Text("Hari ke - 0")
                    .font(.BodyLarge)
                    .foregroundStyle(Color.NeutralPrimaryBlack)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 20)
    }

    private var statCards: some View {
        HStack(spacing: 12) {
            StatCardView(
                icon: "checklist",
                iconColor: .BrandPrimaryGreen,
                title: "Checklist Fase",
                value: "3 checklist",
                subtitle: "2 tugas lagi"
            )

            StatCardView(
                icon: "flag.pattern.checkered",
                iconColor: .BrandPrimaryGreen,
                title: "Panen",
                value: "30 hari",
                subtitle: "menuju panen"
            )
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }
}

#Preview {
    NavigationStack {
        PlantMainView(plantName: "Si Kecil Hijau")
    }
}
