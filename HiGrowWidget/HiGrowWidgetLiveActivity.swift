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
            .background(ContainerRelativeShape().fill(Color.black.gradient))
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
                Group {
                    if context.state.isPaused {
                        Text(String(format: "%02d:%02d", max(0, Int(context.state.pausedTimeLeft)) / 60, max(0, Int(context.state.pausedTimeLeft)) % 60))
                    } else {
                        Text(context.state.targetEndTime, style: .timer)
                    }
                }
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
}
