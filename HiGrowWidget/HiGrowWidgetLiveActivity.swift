//
//  HiGrowWidgetLiveActivity.swift
//  HiGrowWidget
//
//  Created by Jon on 15/06/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct HiGrowWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerActivityAttributes.self) { context in
            HiGrowWidgetView(
                attr: context.attributes,
                state: context.state,
                textColor: .white
            )
            .background(ContainerRelativeShape().fill(Color.green.gradient))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.bottom) {
                    HiGrowWidgetView(
                        attr: context.attributes,
                        state: context.state,
                        textColor: .white
                    )
                }
            } compactLeading: {
                Image(systemName: "leaf.fill")
                    .foregroundColor(.orange)
                    .font(.subheadline)
            } compactTrailing: {
                Text(context.state.targetEndTime, style: .timer)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .frame(width: 45, alignment: .trailing)
                    .multilineTextAlignment(.trailing)
            } minimal: {
                Image(systemName: "leaf.fill")
                    .foregroundColor(.orange)
                    .font(.caption)
            }
        }
    }
    private func timerProgress(for context: ActivityViewContext<TimerActivityAttributes>) -> Double {
       let total = context.attributes.totalDuration
       guard total > 0 else { return 0 }
       let remaining = max(0, context.state.targetEndTime.timeIntervalSinceNow)
       return 1 - (remaining / total)
   }
}
