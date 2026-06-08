//
//  FasePersiapanBenih2View.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih2View: View {
    // phase detail
    let currentDay = 0
    
    // progress bar
    @State var step = 1
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .persiapanBenih
    @State private var items: [ChecklistItem] = []
    
    // timer state
    @State private var isTimerRunning = false
    @State private var isTimerComplete = false
    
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
                .onAppear {
                    items = selectedPhase.checklistTemplates.map { ChecklistItem(template: $0) }
                }
                
                // Timer Section
                if isTimerRunning {
                    VStack(spacing: 16) {
                        CountdownTimerView(
                            TotalHours: 1,
                            Width: 150,
                            Height: 150,
                            onComplete: {
                                isTimerRunning = false
                                isTimerComplete = true
                            }
                        )
                        
                        Text("Timer Perendaman")
                            .font(.BodyMediumSemibold)
                            .foregroundColor(Color.SurfacePrimaryBlack)
                    }
                    .padding(.vertical, 16)
                }
                
                // Bottom Button
                if isTimerComplete {
                    Button(action: {}) {
                        Text("Lanjut ke Fase Semai")
                            .primaryButton(isEnabled: true)
                    }
                } else {
                    Button(action: {
                        isTimerRunning = true
                    }) {
                        Text("Mulai Timer Perendaman")
                            .primaryButton(isEnabled: isAllChecked && !isTimerRunning)
                    }
                    .disabled(isTimerRunning)
                }
            }
            .padding()
        }
    }
}

#Preview {
    FasePersiapanBenih2View()
}
