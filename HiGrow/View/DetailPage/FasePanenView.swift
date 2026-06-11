//
//  FasePanenView.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 08/06/26.
//

import SwiftUI

struct FasePanenView: View {
    let plantName: String
    
    // phase detail
    let currentDay = 22
    
    // progress bar
    @State var step = 5
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .fasePanen
    @State private var items: [ChecklistItem] = []
    
    private var isAllChecked: Bool {
        items.allSatisfy { $0.isChecked }
    }
    
    var body: some View {
        ScrollView {
            VStack (spacing: 24) {
                // Kangkung Image
                VStack(spacing: 12) {
                    Image(.kangkung)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                    
                    HStack {
                        Spacer()
                        if let phase = GrowPhase.phase(for: currentDay) {
                            PhaseDetail(phase: phase, dayNumber: currentDay)
                        }
                    }
                }
                
                ProgressBarView(
                    CurrProgress: $step,
                    labels: ["Persiapan", "Benih", "Semai", "Tumbuh", "Rimbun", "Panen"]
                )
                .padding(.vertical, 8)
                
                HStack {
                    Text("Panduan")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                    Text("0/2")
                        .font(.CaptionLarge)
                        .foregroundColor(Color.NeutralDisabledText)
                }
                
                StepComponent(steps: GrowPhase.fasePanen.steps)
                
                HStack {
                    Text("Informasi")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                    Text("0/3")
                        .font(.CaptionLarge)
                        .foregroundColor(Color.NeutralDisabledText)
                }
                
                VStack {
                    ChecklistComponent(items: $items)
                }
                .onAppear {
                    items = selectedPhase.checklistTemplates.map { ChecklistItem(template: $0) }
                }
                
                // Bottom Button
                NavigationLink(destination: FaseBerhasilView(
                    plantName: plantName,
                    totalDays: 24,
                    harvestDate: "21 Mei 2026"
                )) {
                    Text("Panen")
                        .primaryButton(isEnabled: isAllChecked)
                }
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    NavigationStack {
        FasePanenView(plantName: "Si Kecil Hijau")
    }
}
