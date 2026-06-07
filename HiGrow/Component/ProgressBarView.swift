//
//  ProgressBarView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct ProgressBarView: View {
    @Binding var CurrProgress: Int
    let labels: [String]
    
    var body: some View {
        HStack{
            ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                VStack {
                    HStack (spacing: 0) {
                        ZStack {
                            Circle()
                                .fill(index <= CurrProgress ? Color.BrandAccentYellow : Color.BrandSecondaryGreen)
                                .frame(width:24, height: 24)
                            
                            if index == CurrProgress {
                                Circle()
                                    .stroke(Color.SurfacePrimaryWhite, lineWidth: 3)
                                    .frame(width:24, height: 24)
                            }
                        }
                        
                        if index < labels.count - 1 {
                            Rectangle()
                                .fill(index+1 <= CurrProgress ? Color.BrandAccentYellow : Color.BrandSecondaryGreen)
                                .frame(height: 2)
                                .frame(maxWidth: .infinity)
                        }
                        
                    }
                    Text(label)
                        .font(.CaptionMedium)
                        .foregroundStyle(index <= CurrProgress ? Color.WarningPrimaryYellow : Color.BrandSecondaryGreen)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                }
            }
                
        }
    }
}

#Preview {
    @Previewable @State var step = 2
        ProgressBarView(
            CurrProgress: $step,
            labels: ["Persiapan", "Benih", "Semai", "Tumbuh", "Rimbun", "Panen"]
        )
}
