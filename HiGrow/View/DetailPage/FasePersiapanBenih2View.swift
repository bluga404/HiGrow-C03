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
                    Text("Panduan Persiapan Bibit")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                }
                
                // Custom steps for this phase
                VStack(spacing: 0) {
                    StepRow(number: 1, title: "Bilas Benih", description: "Bilas benih kangkung 2–3 kali agar lebih bersih sebelum direndam.")
                    Divider().overlay(Color.NeutralDisabledBackground.opacity(0.75))
                    StepRow(number: 2, title: "Rendam Benih", description: "Rendam benih selama 1 jam untuk membantu proses perkecambahan.")
                    Divider().overlay(Color.NeutralDisabledBackground.opacity(0.75))
                    StepRow(number: 3, title: "Pilih Benih", description: "Buang benih yang mengapung karena kualitasnya kurang baik.")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 18)
                .background(.ultraThinMaterial)
                .cornerRadius(24)
                .shadow(color: Color.black.opacity(0.2), radius: 15, x: 5, y: 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
                
                HStack {
                    Text("Informasi")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                }
                
                VStack {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Kondisi Biji")
                                .font(.CaptionLarge)
                                .foregroundStyle(Color.NeutralDisabledText)
                            Text("Saya sudah memahami & membasuh biji")
                                .font(.BodyMedium)
                                .foregroundStyle(Color.SurfacePrimaryBlack)
                        }
                        Spacer()
                        Button(action: {}) {
                            Image(systemName: items.first?.isChecked == true ? "checkmark" : "")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color.BrandPrimaryGreen)
                                .frame(width: 22, height: 22)
                                .background(Color.white.opacity(0.95))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .stroke(Color.BrandPrimaryGreen, lineWidth: 2)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 12)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(.ultraThinMaterial)
                .cornerRadius(24)
                .shadow(color: Color.black.opacity(0.2), radius: 15, x: 5, y: 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
                .onAppear {
                    items = [ChecklistItem(title: "Kondisi Biji", description: "Saya sudah memahami & membasuh biji")]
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

private struct StepRow: View {
    let number: Int
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.92))
                    .overlay(
                        Circle()
                            .stroke(Color.BrandPrimaryGreen.opacity(0.85), lineWidth: 1.5)
                    )
                
                Text("\(number)")
                    .font(.CaptionLarge.weight(.medium))
                    .foregroundStyle(Color.BrandPrimaryGreen.opacity(0.95))
            }
            .frame(width: 20, height: 20)
            .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.BodyMedium.weight(.medium))
                    .foregroundStyle(Color.SurfacePrimaryBlack)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(description)
                    .font(.CaptionLarge)
                    .foregroundStyle(Color.NeutralDisabledText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    FasePersiapanBenih2View()
}
