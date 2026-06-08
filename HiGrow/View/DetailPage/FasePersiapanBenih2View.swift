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
    @State private var timerID = UUID()
    @State private var isNavigating = false
    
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
                }
                
                ProgressBarView(
                    CurrProgress: $step,
                    labels: ["Persiapan", "Benih", "Semai", "Tumbuh", "Rimbun", "Panen"]
                )
                .padding(.vertical, 8)
                
                // Timer Section
                VStack(spacing: 16) {
                    CountdownTimerView(
                        TotalSeconds: 10,
                        Width: 280,
                        Height: 280,
                        onComplete: {
                            isTimerRunning = false
                            isTimerComplete = true
                        }
                    )
                    .id(timerID)
                }
                
                // Panduan Persiapan Bibit
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Panduan Persiapan Bibit")
                            .font(.BodyMediumSemibold)
                            .foregroundColor(Color.SurfacePrimaryBlack)
                        Spacer()
                    }
                    
                    StepComponent(steps: selectedPhase.steps.suffix(2))
                }
                
                // Parameter Checklist
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Parameter yang perlu dicek sebelum tahap berikutnya")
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
                }
                
                // Bottom Buttons
                HStack(spacing: 12) {
                    Button(action: {
                        timerID = UUID()
                        isTimerRunning = false
                        isTimerComplete = false
                    }) {
                        Text("Ulangi Rendam")
                            .secondaryButton(isEnabled: isTimerComplete)
                    }
                    .disabled(!isTimerComplete)
                    
                    NavigationLink(destination: FasePersiapanBenih3View(), isActive: $isNavigating) {
                        Button(action: {
                            isNavigating = true
                        }) {
                            Text("Siap Semai")
                                .secondaryButton(isEnabled: isTimerComplete)
                        }
                        .disabled(!isTimerComplete)
                    }
                }
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        FasePersiapanBenih2View()
    }
}
