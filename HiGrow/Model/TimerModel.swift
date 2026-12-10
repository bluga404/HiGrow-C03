//
//  TimerModel.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 13/06/26.
//

import Foundation
import ActivityKit
internal import Combine

struct TimerModel: Identifiable {
    let id = UUID()
    let title: String
    let totalDuration: TimeInterval
    var remainingTime: TimeInterval
    var isRunning: Bool = false

    init(title: String, totalDuration: TimeInterval) {
        self.title = title
        self.totalDuration = totalDuration
        self.remainingTime = totalDuration
    }

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return 1-(remainingTime / totalDuration)
    }

    var formattedTime: String {
        let hours = Int(remainingTime) / 3600
        let minutes = (Int(remainingTime) % 3600) / 60
        let seconds = Int(remainingTime) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    mutating func start() {
        isRunning = true
    }

    mutating func pause() {
        isRunning = false
    }

    mutating func reset() {
        remainingTime = totalDuration
        isRunning = false
    }

    mutating func tick() {
        guard isRunning, remainingTime > 0 else { return }
        remainingTime -= 1
        if remainingTime <= 0 {
            remainingTime = 0
            isRunning = false
        }
    }
}

class TimerManager: ObservableObject {
    @Published var timer: TimerModel
    private var timerTask: Timer?
    private var activity: Activity<TimerActivityAttributes>?
    private let shouldEnableLiveActivity: Bool
    private var onComplete: (() -> Void)?

    init(title: String, duration: TimeInterval, shouldEnableLiveActivity: Bool = true, onComplete: (() -> Void)? = nil) {
        self.timer = TimerModel(title: title, totalDuration: duration)
        self.shouldEnableLiveActivity = shouldEnableLiveActivity
        self.onComplete = onComplete
    }

    func start() {
        guard !timer.isRunning else { return }
        timer.start()
        if shouldEnableLiveActivity {
            if activity == nil {
                startLiveActivity()
            } else {
                updateLiveActivity()
            }
        }
        timerTask = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.timer.tick()
                if self.timer.isRunning == false {
                    self.stopTimer()
                    if self.timer.remainingTime == 0 {
                        if self.shouldEnableLiveActivity { self.endLiveActivity() }
                        self.onComplete?()
                        self.onComplete = nil
                    }
                }
            }
        }
    }

    func pause() {
        timer.pause()
        stopTimer()
        if shouldEnableLiveActivity { updateLiveActivity() }
    }

    func reset() {
        timer.reset()
        stopTimer()
        if shouldEnableLiveActivity { endLiveActivity() }
    }

    private func stopTimer() {
        timerTask?.invalidate()
        timerTask = nil
    }

    // MARK: - Live Activity

    static func endExistingLiveActivities() {
        Task { @MainActor in
            for activity in Activity<TimerActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        if let existing = Activity<TimerActivityAttributes>.activities.first(where: { $0.attributes.timerTitle == timer.title }) {
            activity = existing
            updateLiveActivity()
            return
        }

        let attributes = TimerActivityAttributes(
            timerTitle: timer.title,
            totalDuration: timer.totalDuration
        )
        let state = TimerActivityAttributes.ContentState(
            targetEndTime: Date().addingTimeInterval(timer.remainingTime),
            isPaused: false,
            pausedTimeLeft: timer.remainingTime
        )

        do {
            activity = try Activity.request(attributes: attributes, content: .init(state: state, staleDate: nil))
        } catch {
            print("Failed to start live activity: \(error.localizedDescription)")
        }
    }

    private func updateLiveActivity() {
        guard let activity = activity else { return }

        let state = TimerActivityAttributes.ContentState(
            targetEndTime: Date().addingTimeInterval(timer.remainingTime),
            isPaused: !timer.isRunning,
            pausedTimeLeft: timer.remainingTime
        )

        Task {
            await activity.update(.init(state: state, staleDate: nil))
        }
    }

    private func endLiveActivity() {
        guard let activity = activity else { return }

        let state = TimerActivityAttributes.ContentState(
            targetEndTime: Date().addingTimeInterval(timer.remainingTime),
            isPaused: true,
            pausedTimeLeft: timer.remainingTime
        )

        Task {
            await activity.end(.init(state: state, staleDate: nil), dismissalPolicy: .immediate)
        }
        self.activity = nil
    }

    deinit {
        stopTimer()
    }
}
