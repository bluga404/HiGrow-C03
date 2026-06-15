//
//  HiGrowWidgetLiveActivity.swift
//  HiGrowWidget
//
//  Created by Jon on 15/06/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

import ActivityKit
import WidgetKit
import SwiftUI

struct HiGrowWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerActivityAttributes.self) { context in
            // Lock Screen
            HiGrowWidgetView(
                attr: context.attributes,
                state: context.state
            )
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack {
                        Image(systemName: "leaf.fill")
                            .foregroundColor(.orange)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.targetEndTime, style: .timer)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                }
                DynamicIslandExpandedRegion(.center) {
                    //
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.attributes.timerTitle)
                        .font(.caption2)
                }
            } compactLeading: {
                // code
                Image(systemName: "leaf.fill")
                    .foregroundColor(.orange)
            } compactTrailing: {
                // code
                Text(context.state.targetEndTime, style: .timer)
                    .font(.caption2)
                    .fontWeight(.semibold)
            } minimal: {
                // code
                Image(systemName: "leaf.fill")
                    .foregroundColor(.orange)
            }
        }
    }
}
