//
//  FasePersiapanBenih4View.swift
//  HiGrow
//
//  Created by Yusuf Dwi Kurniawan on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih4View: View {
    let plantName: String
    
    // phase detail
    let currentDay = 4
    
    // progress bar
    @State var step = 1
    
    // checklist component
    @State private var selectedPhase: GrowPhase = .persiapanBenih
    @State private var items: [ChecklistItem] = [
        ChecklistItem(
            title: "Semua benih sudah pecah dan muncul kecambah",
            description: "Kondisi Biji",
            isChecked: true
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
                    Text("Panduan Persiapan Bibit")
                        .font(.BodyMediumSemibold)
                        .foregroundColor(Color.SurfacePrimaryBlack)
                    Spacer()
                }
                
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
                NavigationLink(destination: FaseSemaiView(plantName: plantName)) {
                    Text("Lanjut ke Fase Semai")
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
        FasePersiapanBenih4View(plantName: "Si Kecil Hijau")
    }
}
