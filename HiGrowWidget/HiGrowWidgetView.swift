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
    
    var body: some View {
        Text("A \(attr.timerTitle)")
        Text("Timer \(state.targetEndTime)")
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
