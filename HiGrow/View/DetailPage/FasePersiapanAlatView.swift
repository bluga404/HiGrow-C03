//
//  FasePersiapanAlatView.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanAlatView: View {
    let plantName: String
    
    // phase detail
    let currentDay = 0
    
    // progress bar
    @State var step = 0
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .persiapanAlat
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
                    Text("Alat dan Bahan")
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
                .onAppear {
                    items = selectedPhase.checklistTemplates.map { ChecklistItem(template: $0) }
                }
                
                // Bottom Button
                NavigationLink(destination: FasePersiapanBenih1View(plantName: plantName)) {
                    Text("Mulai Perjalanan")
                        .primaryButton(isEnabled: isAllChecked)
                }
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        FasePersiapanAlatView(plantName: "Si Kecil Hijau")
    }
}
