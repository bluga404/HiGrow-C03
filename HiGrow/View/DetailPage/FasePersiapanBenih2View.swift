//
//  FasePersiapanView.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih2View: View {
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
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    
                    Image("Kangkung")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                    
                    ProgressBarView(
                        CurrProgress: $currentProgress,
                        labels: phaseLabels
                    )
                    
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
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Panduan Persiapan Bibit")
                            .font(.BodyMedium.weight(.semibold))
                            .foregroundStyle(Color.SurfacePrimaryBlack)
                        
                        StepComponent(
                            steps: Array(phase.steps.dropFirst(3).prefix(5))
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
                        Text("Siap ke fase rockwool")
                    }
                    .primaryButton(isEnabled: isReady)
                    .disabled(!isReady)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Fase Benih - 2")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        FasePersiapanBenih2View()
    }
}
