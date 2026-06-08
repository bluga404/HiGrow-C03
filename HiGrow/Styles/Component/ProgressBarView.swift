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
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                    VStack(spacing: 8) {
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(index <= CurrProgress ? Color.BrandAccentYellow : Color.BrandAccentGreen)
                                .frame(height: 2)
                                .frame(maxWidth: .infinity)
                                .opacity(index > 0 ? 1 : 0)

                            ZStack {
                                Circle()
                                    .fill(index <= CurrProgress ? Color.BrandAccentYellow : Color.BrandAccentGreen)
                                    .frame(width: 24, height: 24)

                                if index == CurrProgress {
                                    Circle()
                                        .stroke(Color.SurfacePrimaryWhite, lineWidth: 3)
                                        .frame(width: 24, height: 24)
                                }
                            }

                            Rectangle()
                                .fill(index < CurrProgress ? Color.BrandAccentYellow : Color.BrandAccentGreen)
                                .frame(height: 2)
                                .frame(maxWidth: .infinity)
                                .opacity(index < labels.count - 1 ? 1 : 0)
                        }

                        Text(label)
                            .font(.CaptionMedium)
                            .foregroundStyle(index <= CurrProgress ? Color.WarningPrimaryYellow : Color.BrandAccentGreen)
                            .multilineTextAlignment(.center)
                    }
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
