//
//  FasePersiapanBenih2View.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih2View: View {
    let plantName: String
    
    // phase detail
    let currentDay = 2
    
    // progress bar
    @State var step = 1
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .persiapanBenih
    @State private var items: [ChecklistItem] = [
        ChecklistItem(
            title: "Saya sudah memahami & membasuh biji",
            description: "Kondisi Biji",
            isChecked: false
        )
    ]
    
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
                    Spacer()
                    
                    CountdownTimerView(
                        TotalHours: 1,
                        Width: 200,
                        Height: 200
                    ) {
                        print("Timer selesai")
                    }
                    
                    Spacer()
                }
                
                HStack {
                    Text("Panduan Persiapan Bibit")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                }
                
                StepComponent(steps: Array(selectedPhase.steps.dropFirst(3).prefix(5)))
                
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
                NavigationLink(destination: FasePersiapanBenih3View(plantName: plantName)) {
                    Text("Siap ke fase rockwool")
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
        FasePersiapanBenih2View(plantName: "Si Kecil Hijau")
    }
}
