//
//  FasePersiapanBenih1View.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih1View: View {
    // phase detail
    let currentDay = 0
    
    // progress bar
    @State var step = 1
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .persiapanBenih
    @State private var items = [
        ChecklistItem(title: "Saya sudah memahami & membasuh biji" , description: "Kondisi Biji")
    ]
    
    private var isAllChecked: Bool {
        items.allSatisfy { $0.isChecked }
    }
    
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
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
                    Text("0/\(selectedPhase.steps.count)")
                        .font(.CaptionLarge)
                        .foregroundColor(Color.NeutralDisabledText)
                }
                
                StepComponent(steps: selectedPhase.steps)
                
                HStack {
                    Text("Informasi")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                    Text("\(items.filter(\.isChecked).count)/\(items.count)")
                        .font(.CaptionLarge)
                        .foregroundColor(Color.NeutralDisabledText)
                }
                
                VStack {
                    ChecklistComponent(items: $items)
                }
                
                // Bottom Button
                NavigationLink(destination: FasePersiapanBenih2View()) {
                    Text("Mulai Timer Perendaman")
                        .primaryButton(isEnabled: isAllChecked)
                }
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        FasePersiapanBenih1View()
    }
}
