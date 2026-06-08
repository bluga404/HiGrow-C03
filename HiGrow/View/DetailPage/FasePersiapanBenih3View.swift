//
//  FasePersiapanView.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih3View: View {
    private let phase: GrowPhase = .persiapanBenih
    
    @State private var currentProgress = 1
    
    @State private var informasiItems: [ChecklistItem] = [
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
                            TotalHours: 0,
                            Width: 230,
                            Height: 230
                        )
                        
                        Spacer()
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Panduan Persiapan Bibit")
                            .font(.BodyMedium.weight(.semibold))
                            .foregroundStyle(Color.SurfacePrimaryBlack)
                        
                        StepComponent(
                            steps: Array(phase.steps.dropFirst(3).prefix(2))
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Parameter yang perlu dicek sebelum tahap berikutnya")
                            .font(.BodyMedium.weight(.semibold))
                            .foregroundStyle(Color.SurfacePrimaryBlack)
                        
                        ChecklistComponent(
                            items: $informasiItems,
                            width: 370
                        )
                    }
                    
                    Button {
                        
                    } label: {
                        Text("Lanjut ke Tahap Berikutnya")
                    }
                    .primaryButton(isEnabled: isReady)
                    .disabled(!isReady)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Fase Benih - 3")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        FasePersiapanBenih3View()
    }
}
