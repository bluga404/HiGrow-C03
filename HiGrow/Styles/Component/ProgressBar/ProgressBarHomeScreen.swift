//
//  ProgressBarHomeScreen.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 12/06/26.
//

import SwiftUI

struct ProgressBarHomeScreen: View {
    let currentPhase: GrowPhase

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Progress Tanaman")
                .font(.headline)
                .foregroundColor(.NeutralPrimaryWhite)
                .padding(.bottom, 40)

            GeometryReader { geometry in
                let phases = GrowPhase.allCases
                let count = CGFloat(phases.count)
                let circleDiameter: CGFloat = 18
                let activeDiameter: CGFloat = 26
                let radius = circleDiameter / 2
                let horizontalPadding: CGFloat = activeDiameter / 2
                let availableWidth = geometry.size.width - horizontalPadding * 2
                let stepWidth = availableWidth / (count - 1)
                let centerY: CGFloat = 0

                ZStack(alignment: .leading) {
                    // Lines
                    ForEach(0..<phases.count - 1, id: \.self) { index in
                        let startX = horizontalPadding + CGFloat(index) * stepWidth + radius
                        let endX = horizontalPadding + CGFloat(index + 1) * stepWidth - radius
                        let isCompleted = phases[index].orderIndex < currentPhase.orderIndex

                        Path { path in
                            path.move(to: CGPoint(x: startX, y: centerY))
                            path.addLine(to: CGPoint(x: endX, y: centerY))
                        }
                        .stroke(isCompleted ? Color.white : Color.white.opacity(0.4), lineWidth: 3)
                    }

                    // Circles
                    ForEach(Array(phases.enumerated()), id: \.element) { index, phase in
                        let x = horizontalPadding + CGFloat(index) * stepWidth
                        let isActive = phase == currentPhase
                        let isCompleted = phase.orderIndex < currentPhase.orderIndex

                        Group {
                            if isActive {
                                Circle()
                                    .fill(Color.WarningPrimaryYellow)
                                    .frame(width: activeDiameter, height: activeDiameter)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: 3)
                                    )
                            } else {
                                Circle()
                                    .fill(isCompleted ? Color.white : Color.white.opacity(0.4))
                                    .frame(width: circleDiameter, height: circleDiameter)
                            }
                        }
                        .position(x: x, y: centerY)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Labels
                ForEach(Array(phases.enumerated()), id: \.element) { index, phase in
                    let x = horizontalPadding + CGFloat(index) * stepWidth
                    let isActive = phase == currentPhase

                    Text(phase.shortName)
                        .font(.CaptionLarge)
                        .foregroundColor(isActive ? .NeutralPrimaryWhite : .NeutralPrimaryWhite.opacity(0.6))
                        .fontWeight(isActive ? .bold : .regular)
                        .lineLimit(1)
                        .position(x: x, y: centerY + activeDiameter / 2 + 16)
                }
            }
            .frame(height: 50)
        }
        .padding(20)
        .background(Color.BrandPrimaryGreen)
        .cornerRadius(16)
    }
}

extension GrowPhase {
    var orderIndex: Int {
        switch self {
        case .persiapanAlat:  return 0
        case .persiapanBenih: return 1
        case .faseSemai:      return 2
        case .faseTumbuh:     return 3
        case .faseRimbun:     return 4
        case .fasePanen:      return 5
        }
    }
}

#Preview {
    ProgressBarHomeScreen(currentPhase: .faseTumbuh)
        .padding()
}
