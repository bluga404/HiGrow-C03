//
//  FasePersiapanBenih3View.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct FasePersiapanBenih3View: View {
    // phase detail
    let currentDay = 0
    
    // progress bar
    @State var step = 1
    
    // checklist component
    @State private var items: [ChecklistItem] = [
        ChecklistItem(title: "Semua bijih sudah pecah dan muncul kecambah", description: "Kondisi Biji", isChecked: false)
    ]
    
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
                
                // Panduan Persiapan Bibit
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Panduan Persiapan Bibit")
                            .font(.BodyMediumSemibold)
                            .foregroundColor(Color.SurfacePrimaryBlack)
                        Spacer()
                    }
                    
                    StepComponent(steps: Array(GrowPhase.persiapanBenih.steps.suffix(4)))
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
                }
                
                // Bottom Button
                NavigationLink(destination: FaseSemaiView()) {
                    Text("Lanjut ke Fase Semai")
                        .primaryButton(isEnabled: isAllChecked)
                }
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        FasePersiapanBenih3View()
    }
}
