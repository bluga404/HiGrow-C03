//
//  TimerComponent.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 13/06/26.
//

import SwiftUI

struct TimerComponent: View {
    @ObservedObject var manager: TimerManager

    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(Color.BrandPrimaryGreen.opacity(0.2), lineWidth: 12)
                    .frame(width: 120, height: 120)

                Circle()
                    .trim(from: 0, to: manager.timer.progress)
                    .stroke(Color.BrandPrimaryGreen, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))

                Image(systemName: "timer")
                    .font(.title2)
                    .foregroundColor(Color.BrandPrimaryGreen)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(manager.timer.title)
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralPrimaryBlack)
                    .lineLimit(2)

                Text(manager.timer.formattedTime)
                    .font(.system(size: 30, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.BrandPrimaryGreen)
                
            }
        }
        .padding(20)
        .background(Color.WarningSurfaceYellow.opacity(0.2))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.WarningPrimaryYellow, lineWidth: 2)
        )
    }
}

#Preview {
    TimerComponent(
        manager: TimerManager(
            title: "Perendaman Benih akan berlangsung selama 1 jam",
            duration: 60
        )
    )
    .padding()
}
