//
//  FasePersiapanView.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//


import SwiftUI

struct FasePersiapanBenihView: View {
    private let phase: GrowPhase = .persiapanBenih
    
    @State private var currentProgress = 1
    
    @State private var informasiItems: [ChecklistItem] = [
        ChecklistItem(
            title: "Saya sudah memahami & membasuh biji",
            description: "Kondisi Biji",
            isChecked: false
        )
    ]
    
    private var phaseLabels: [String] {
        GrowPhase.allCases.map { $0.shortName }
    }
    
    private var checkedCount: Int {
        informasiItems.filter { $0.isChecked }.count
    }
    
    private var isReady: Bool {
        informasiItems.allSatisfy { $0.isChecked }
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        Image("OnBoard1")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 220)
                        
                        ProgressBarView(
                            CurrProgress: $currentProgress,
                            labels: phaseLabels
                        )
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Panduan Persiapan Bibit")
                                .font(.BodyMedium.weight(.semibold))
                                .foregroundStyle(Color.SurfacePrimaryBlack)
                            
                            StepComponent(
                                steps: Array(phase.steps.prefix(3))
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Informasi")
                                    .font(.BodyMedium.weight(.semibold))
                                    .foregroundStyle(Color.SurfacePrimaryBlack)
                                
                                Spacer()
                                
                                Text("\(checkedCount)/\(informasiItems.count)")
                                    .font(.CaptionMedium)
                                    .foregroundStyle(Color.BrandPrimaryGreen)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.BrandPrimaryGreen.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                            
                            ChecklistComponent(
                                items: $informasiItems,
                                width: 370
                            )
                        }
                        Button {
                            
                        } label: {
                            Text("Siap Semai")
                        }
                        .primaryButton(isEnabled: isReady)
                        .disabled(!isReady)
                        
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
                
            }
        }
        .navigationTitle("Fase Benih - 1")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        FasePersiapanBenihView()
    }
}
