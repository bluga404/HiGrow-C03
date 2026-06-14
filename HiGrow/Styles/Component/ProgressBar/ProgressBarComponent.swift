//
//  ProgressBarComponent.swift
//  HiGrow
//
//  Created by Jon on 14/06/26.
//

import SwiftUI

struct ProgressBarComponent: View {
    let phaseProgress: PhaseProgress

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(phaseProgress.phase.displayName)
                    .font(.BodyMediumSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                Spacer()

                Text("\(phaseProgress.checkedCount)/\(phaseProgress.totalItems)")
                    .font(.BodyMediumSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.NeutralDisabledBackground)
                        .frame(height: 10)

                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.BrandPrimaryGreen)
                        .frame(width: geometry.size.width * min(max(phaseProgress.progress, 0), 1), height: 10)
                        .animation(.easeInOut(duration: 0.3), value: phaseProgress.progress)
                }
            }
            .frame(height: 10)
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ProgressBarComponent(phaseProgress: PhaseProgress(phase: .persiapanAlat, checkedItems: []))
        ProgressBarComponent(phaseProgress: PhaseProgress(phase: .faseSemai, checkedItems: Set(ChecklistData.faseSemai.prefix(3).map(\.id))))
        ProgressBarComponent(phaseProgress: PhaseProgress(phase: .faseTumbuh, checkedItems: Set(ChecklistData.faseTumbuh.map(\.id))))
    }
    .padding()
}
