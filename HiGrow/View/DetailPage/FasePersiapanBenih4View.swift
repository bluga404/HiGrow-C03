//
//  FasePersiapanView.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih4View: View {
    private let phase: GrowPhase = .persiapanBenih
    
    @State private var currentProgress = 1
    
    @State private var informasiItems: [ChecklistItem] = [
        ChecklistItem(
            title: "Semua benih sudah pecah dan muncul kecambah",
            description: "Kondisi Biji ⓘ",
            isChecked: true
        )
    ]
    
    private var phaseLabels: [String] {
        GrowPhase.allCases.map { $0.shortName }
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
                        .frame(height: 200)
                    
                    ProgressBarView(
                        CurrProgress: $currentProgress,
                        labels: phaseLabels
                    )
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Panduan Persiapan Bibit")
                            .font(.BodyMedium.weight(.semibold))
                            .foregroundStyle(Color.SurfacePrimaryBlack)
                        
                        StepComponent(
                            steps: [
                                PhaseStep(
                                    number: 6,
                                    title: "Potong & Susun Rockwool (2x2 cm)",
                                    description: "Potong rockwool menjadi kotak kecil dan taruh di dalam keranjang jaring baki."
                                ),
                                PhaseStep(
                                    number: 7,
                                    title: "Aturan Kelembapan (Kritis)",
                                    description: "Basahi rockwool. Media harus lembap dingin, bukan banjir menggenang atau becek! Air berlebih mengusir udara dan membuat biji kangkung membusuk."
                                ),
                                PhaseStep(
                                    number: 8,
                                    title: "Satu Lubang 9 Biji (Pola 3x3)",
                                    description: "Letakkan 9 butir biji merata. Mengelompokkan biji di satu titik akan membuat tanaman kerdil karena berebut ruang tumbuh."
                                ),
                                PhaseStep(
                                    number: 9,
                                    title: "Transisi Fase Gelap ke Sinar (Matahari)",
                                    description: "Tutup rapat wadah semai agar kedap cahaya selama 24 jam. Setelah berkecambah, segera pindahkan ke area bersinar. Jaga baki plastik bawah terlindung bayangan agar air tidak panas tersengat matahari langsung."
                                )
                            ]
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
                        Text("Lanjut ke Fase Semai")
                    }
                    .primaryButton(isEnabled: isReady)
                    .disabled(!isReady)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Fase Benih - 4")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var notificationBanner: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.NeutralDisabledText.opacity(0.4), lineWidth: 1)
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "sparkles")
                        .foregroundStyle(Color.NeutralDisabledText)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Siklus Perendaman Selesai")
                    .font(.BodyMedium.weight(.semibold))
                    .foregroundStyle(Color.SurfacePrimaryBlack)
                
                Text("Cek benih Si Kecil kamu sekarang!")
                    .font(.BodyMedium)
                    .foregroundStyle(Color.SurfacePrimaryBlack)
            }
            
            Spacer()
            
            Text("9:41 AM")
                .font(.CaptionLarge)
                .foregroundStyle(Color.NeutralDisabledText)
        }
        .padding(14)
        .background(Color.BrandPrimaryGreen.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

#Preview {
    NavigationStack {
        FasePersiapanBenih4View()
    }
}
