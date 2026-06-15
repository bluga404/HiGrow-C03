//
//  HiGrowWidgetView.swift
//  HiGrow
//
//  Created by Jon on 15/06/26.
//

import SwiftUI

struct HiGrowWidgetView: View {
    
    let attr: TimerActivityAttributes
    let state: TimerActivityAttributes.ContentState
    
    var textColor: Color = .white
    
    var body: some View {
        HStack {
            
            // Ganti warna button ke white
            HStack(spacing: 12) {
                Button {
                    // code
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(textColor)
                }
                
                Button {
                    // code
                } label: {
                    Image(systemName: state.isPaused ? "play.fill" : "pause.fill")
                        .foregroundColor(textColor)
                }
            }
            
            // Ganti ke White
            Text(attr.timerTitle)
                .foregroundColor(textColor)

            // Ganti ke White
            Text(formattedTime(from: state.targetEndTime))
                .foregroundColor(textColor)

        }
        .padding(.horizontal)
        .padding(.vertical)
        .frame(maxWidth: .infinity)
    }
    private func formattedTime(from endDate: Date) -> String {
        let remaining = max(0, endDate.timeIntervalSinceNow)
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    HiGrowWidgetView(
        attr: TimerActivityAttributes(timerTitle: "Preview Timer", totalDuration: 30),
        state: TimerActivityAttributes.ContentState(
            targetEndTime: Date().addingTimeInterval(30),
            isPaused: false,
            pausedTimeLeft: 0
        )
    )
}
