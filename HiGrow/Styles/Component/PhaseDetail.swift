//
//  PhaseDetail.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 08/06/26.
//

import SwiftUI

struct PhaseDetail: View {
    
    let phase: GrowPhase
    let dayNumber: Int
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "calendar")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.BrandPrimaryGreen)
                
            Text("\(phase.displayName) - \(phase.dayLabel)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.BrandPrimaryGreen)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial.opacity(0.5))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(Color.BrandPrimaryGreen, lineWidth: 2)
        )
    }
}

#Preview {
    PhaseDetail(phase: .faseRimbun, dayNumber: 10)
}
