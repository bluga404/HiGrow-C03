//
//  ProgressCardView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct ProgressCardView: View {
    @Binding var currentPhase: Int
    let phases: [GrowPhase]
    let onViewDetail: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Progress Fase Tanaman")
                .font(.BodyLarge.weight(.semibold))
                .foregroundStyle(Color.NeutralPrimaryWhite)

            ProgressBarView(
                CurrProgress: $currentPhase,
                labels: phases.map { $0.shortName }
            )

            Button {
                onViewDetail?()
            } label: {
                Text("Lihat detail fase")
                    .font(.ButtonCTA)
                    .foregroundStyle(Color.NeutralPrimaryWhite)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.NeutralPrimaryWhite, lineWidth: 1.5)
                    )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.BrandPrimaryGreen)
        )
    }
}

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
    @Previewable @State var phase = 0
    ProgressCardView(
        currentPhase: $phase,
        phases: GrowPhase.allCases,
        onViewDetail: nil
    )
    .padding()
}
