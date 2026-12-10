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
            
            Group {
                if state.isPaused {
                    Text(formattedTime(state.pausedTimeLeft))
                } else {
                    Text(state.targetEndTime, style: .timer)
                }
            }
            .font(.system(size: 45))
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .foregroundColor(textColor)
        }
        .padding(.horizontal)
        .padding(.vertical)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    private func formattedTime(_ remaining: TimeInterval) -> String {
        let seconds = max(0, Int(remaining))
        return String(format: "%02d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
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
