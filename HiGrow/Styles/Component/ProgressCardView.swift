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

#Preview {
    @Previewable @State var phase = 0
    ProgressCardView(
        currentPhase: $phase,
        phases: GrowPhase.allCases,
        onViewDetail: nil
    )
    .padding()
}
