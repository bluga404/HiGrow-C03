//
//  FaseSemaiView.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct FaseSemaiView: View {
    let plantName: String
    
    // phase detail
    let currentDay = 7
    
    // progress bar
    @State var step = 2
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .faseSemai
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
                }
                
                StepComponent(steps: GrowPhase.faseSemai.steps)
                
                HStack {
                    Text("Informasi")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                }
                
                VStack {
                    ChecklistComponent(items: $items)
                }
                .onAppear {
                    items = selectedPhase.checklistTemplates.map { ChecklistItem(template: $0) }
                }
                
                // Bottom Button
                NavigationLink(destination: FaseTumbuhView(plantName: plantName)) {
                    Text("Lanjut ke Fase Tumbuh")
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
        FaseSemaiView(plantName: "Si Kecil Hijau")
    }
}
