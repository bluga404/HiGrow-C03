//
//  FasePersiapanBenih3View.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih3View: View {
    let plantName: String
    
    // phase detail
    let currentDay = 3
    
    // progress bar
    @State var step = 1
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .persiapanBenih
    @State private var items: [ChecklistItem] = [
        ChecklistItem(
            title: "Semua Biji Mengapung Sudah Dibuang",
            description: "Kondisi Biji",
            isChecked: false
        ),
        ChecklistItem(
            title: "Kulit Biji Melunak Sempurna",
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
                        TotalHours: 0,
                        Width: 230,
                        Height: 230
                    )
                    
                    Spacer()
                }
                
                HStack {
                    Text("Panduan Persiapan Bibit")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                }
                
                StepComponent(steps: Array(selectedPhase.steps.dropFirst(3).prefix(2)))
                
                HStack {
                    Text("Parameter yang perlu dicek sebelum tahap berikutnya")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                }
                
                VStack {
                    ChecklistComponent(items: $items)
                }
                
                // Bottom Button
                NavigationLink(destination: FasePersiapanBenih4View(plantName: plantName)) {
                    Text("Lanjut ke Tahap Berikutnya")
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
        FasePersiapanBenih3View(plantName: "Si Kecil Hijau")
    }
}
