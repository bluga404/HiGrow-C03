//
//  FaseTumbuhView.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct FaseTumbuhView: View {
    @State private var currentPhase: Int = 3
    @State private var informasiItems: [ChecklistItem] = [
        ChecklistItem(title: "500 PPM", description: "Nutrisi", isChecked: false),
        ChecklistItem(title: "Tinggi batang 6-10 cm", description: "Kondisi Batang", isChecked: false),
        ChecklistItem(title: "Semakin Panjang", description: "Kondisi Akar", isChecked: false)
    ]
    @State private var reminders: [Reminder] = [
        Reminder(title: "Cek Kondisi Air"),
        Reminder(title: "Cek Kondisi Air")
    ]

    private var isAllChecked: Bool {
        informasiItems.allSatisfy { $0.isChecked }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Plant Image
                Image(.kangkung)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .padding(.horizontal)

                // Day Badge
                HStack {
                    Spacer()
                    PhaseDetail(phase: GrowPhase.faseTumbuh, dayNumber: 8)
                }
                .padding(.trailing, 20)

                // Progress Bar
                ProgressBarView(
                    CurrProgress: $currentPhase,
                    labels: ["Persiapan", "Semai", "Bibit", "Tumbuh", "Rimbun", "Panen"]
                )
                .padding(.horizontal)

                // Panduan Section
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Panduan")
                            .font(.BodyMediumSemibold)
                            .foregroundColor(Color.SurfacePrimaryBlack)
                        Spacer()
                    }
                    .padding(.horizontal)

                    StepComponent(steps: GrowPhase.faseTumbuh.steps)
                        .padding(.horizontal)
                }

                // Informasi Section
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Informasi")
                            .font(.BodyMediumSemibold)
                            .foregroundColor(Color.SurfacePrimaryBlack)
                        Spacer()
                        Text("0/3")
                            .font(.CaptionLarge)
                            .foregroundColor(Color.NeutralDisabledText)
                    }
                    .padding(.horizontal)

                    ChecklistComponent(items: $informasiItems)
                        .padding(.horizontal)
                }

                // Reminder Aktif Section
                ReminderList(reminders: $reminders)

                // Bottom Button
                Button(action: {}) {
                    Text("Lanjut ke Fase Rimbun")
                        .primaryButton(isEnabled: isAllChecked)
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Fase Tumbuh")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    FaseTumbuhView()
}
