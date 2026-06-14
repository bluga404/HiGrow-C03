//
//  ProgressBarComponent.swift
//  HiGrow
//
//  Created by Jon on 14/06/26.
//

import SwiftUI

struct ProgressBarComponent: View {
    let progress: Double
    let total: Int
    let completed: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Progress")
                    .font(.BodyMediumSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                Spacer()

                Text("\(completed)/\(total)")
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
                        .frame(width: geometry.size.width * min(max(progress, 0), 1), height: 10)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 10)
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ProgressBarComponent(progress: 0.0, total: 8, completed: 0)
        ProgressBarComponent(progress: 0.5, total: 8, completed: 4)
        ProgressBarComponent(progress: 1.0, total: 8, completed: 8)
    }
    .padding()
}
