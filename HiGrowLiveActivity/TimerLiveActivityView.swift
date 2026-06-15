//
//  TimerLiveActivityView.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 14/06/26.
//

import SwiftUI

struct TimerLiveActivityView: View {
    
    let attr: TimerActivityAttributes
    let state: TimerActivityAttributes.ContentState
    
    var body: some View {
        Text("A \(attr.timerTitle)")
        Text("Timer \(state.targetEndTime)")
    }
}

#Preview {
    TimerLiveActivityView(
        attr: TimerActivityAttributes(timerTitle: "Preview Timer", totalDuration: 30),
        state: TimerActivityAttributes.ContentState(
            targetEndTime: Date().addingTimeInterval(30),
            isPaused: false,
            pausedTimeLeft: 0
        )
    )
}
