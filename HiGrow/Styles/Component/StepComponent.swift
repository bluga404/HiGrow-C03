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
            .background(.ultraThinMaterial)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.2), radius: 15, x: 5, y: 10)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
        }
        .frame(width: width, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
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
