//
//  StepComponent.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 07/06/26.
//

import SwiftUI

struct StepComponent<Item: StepComponentItem>: View {
    let steps: [Item]
    let width: CGFloat
    let cornerRadius: CGFloat

    init(
        steps: [Item],
        width: CGFloat = 370,
        cornerRadius: CGFloat = 26
    ) {
        self.steps = steps
        self.width = width
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.98),
                            Color.white.opacity(0.94)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color.BrandSecondaryGreen.opacity(0.08),
                            Color.clear
                        ],
                        center: .topLeading,
                        startRadius: 10,
                        endRadius: 260
                    )
                )
                .blur(radius: 12)
            
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    StepRowView(step: step)

                    if index < steps.count - 1 {
                        Divider()
                            .overlay(Color.SurfacePrimaryWhite.opacity(0.55))
                            .padding(.vertical, 12)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
        }
        .frame(width: width, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color.white.opacity(0.90))
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(1.0),
                            Color.BrandPrimaryGreen.opacity(0.12)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.BrandPrimaryGreen.opacity(0.06), radius: 16, x: 0, y: 8)
    }
}

private struct StepRowView<Item: StepComponentItem>: View {
    let step: Item

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.92))
                    .overlay(
                        Circle()
                            .stroke(Color.BrandPrimaryGreen.opacity(0.85), lineWidth: 1.5)
                    )

                Text("\(step.number)")
                    .font(.CaptionLarge.weight(.medium))
                    .foregroundStyle(Color.BrandPrimaryGreen.opacity(0.95))
            }
            .frame(width: 20, height: 20)
            .padding(.top, 2)

            VStack(alignment: .leading, spacing: 3) {
                Text(step.title)
                    .font(.BodyMedium.weight(.medium))
                    .foregroundStyle(Color.SurfacePrimaryBlack)
                    .fixedSize(horizontal: false, vertical: true)

                Text(step.description)
                    .font(.CaptionLarge)
                    .foregroundStyle(Color.NeutralDisabledText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
    }
}

#Preview {
    StepComponent(steps: GrowPhase.persiapanBenih.steps)
}
