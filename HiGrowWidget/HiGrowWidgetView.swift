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
    
    var textColor: Color = .green
    
    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            HStack(spacing: 30) {
                Link(destination: URL(string: "higrow://timer/stop")!) {
                    Image(systemName: "stop")
                        .foregroundStyle(textColor)
                }
                
                Text(attr.timerTitle)
                    .foregroundColor(textColor)
            }
            
            Text(formattedTime(from: state.targetEndTime))
                .font(.system(size: 45))
                .foregroundColor(textColor)
        }
        .padding(.horizontal)
        .padding(.vertical)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    private func formattedTime(from endDate: Date) -> String {
        let remaining = endDate.timeIntervalSinceNow
        guard remaining > 0 else { return "00:00" }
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
