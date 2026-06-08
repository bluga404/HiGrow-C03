//
//  PlantMainView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct PlantMainView: View {
    let plantName: String
    @State private var currentPhase = 0

    private let phases = GrowPhase.allCases

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    plantHeader
                    ProgressCardView(
                        currentPhase: $currentPhase,
                        phases: phases,
                        onViewDetail: nil
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                    statCards
                }
                .padding(.bottom, 24)
            }
            .background(Color.NeutralDisabledBackground.opacity(0.3))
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
    PlantMainView(plantName: "Si Kecil Hijau")
}
