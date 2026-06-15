//
//  TimerActivityAttributes.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 14/06/26.
//

import Foundation
import ActivityKit

struct TimerActivityAttributes: ActivityAttributes {
    // 1. Constant Content (Static Data)
    let timerTitle: String
    let totalDuration: TimeInterval
    
    struct ContentState: Codable, Hashable {
        // 2. Variable Content (Dynamic Data)
        var targetEndTime: Date
        var isPaused: Bool
        var pausedTimeLeft: TimeInterval
    }
}
