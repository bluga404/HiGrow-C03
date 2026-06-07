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
    @State private var checklistItems: [ChecklistItem] = [
        .init(title: "Media tanam", isChecked: true),
        .init(title: "Keranjang/baki", isChecked: true),
        .init(title: "Wadah air", isChecked: true),
        .init(title: "Pinset", isChecked: false),
        .init(title: "Benih kangkung", isChecked: false),
    ]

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
                    WarningCheckView(isCheckCompleted: false)
                        .padding(.horizontal, 24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ChecklistCardView(
                        title: "Checklist Fase Ini",
                        items: checklistItems,
                        onViewAll: nil
                    )
                    .padding(.top, 20)
                }
                .padding(.bottom, 24)
            }
            .background(Color.NeutralDisabledBackground.opacity(0.3))
        }
    }

    private var plantHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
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

            Spacer()

            Button {
            } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 28))
                    .foregroundStyle(Color.BrandPrimaryGreen)
                    .padding(8)
                    .background(Color.BrandSecondaryGreen)
                    .clipShape(Circle())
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
