//
//  FaseRimbunView.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 08/06/26.
//

import SwiftUI

struct FaseRimbunView: View {
    let plantName: String
    
    // phase detail
    let currentDay = 15
    
    // progress bar
    @State var step = 4
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .faseRimbun
    @State private var items: [ChecklistItem] = []
    
    // reminder
    @State private var reminders: [Reminder] = [
        Reminder(title: "Cek Nutrisi"),
        Reminder(title: "Cek Kondisi Air")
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
                    Text("Panduan")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                    Text("0/4")
                        .font(.CaptionLarge)
                        .foregroundColor(Color.NeutralDisabledText)
                }
                
                StepComponent(steps: GrowPhase.faseRimbun.steps)
                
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
                
                ReminderList(reminders: $reminders)
                
                // Bottom Button
                NavigationLink(destination: FasePanenView(plantName: plantName)) {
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
        FaseRimbunView(plantName: "Si Kecil Hijau")
    }
}
