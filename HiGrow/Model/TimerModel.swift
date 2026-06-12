//
//  TimerModel.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 13/06/26.
//

import Foundation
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
        return 1 - (remainingTime / totalDuration)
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

    init(title: String, duration: TimeInterval) {
        self.timer = TimerModel(title: title, totalDuration: duration)
    }

    func start() {
        guard !timer.isRunning else { return }
        timer.start()
        timerTask = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.timer.tick()
                if self?.timer.isRunning == false {
                    self?.stopTimer()
                }
            }
        }
    }

    func pause() {
        timer.pause()
        stopTimer()
    }

    func reset() {
        timer.reset()
        stopTimer()
    }

    private func stopTimer() {
        timerTask?.invalidate()
        timerTask = nil
    }

    deinit {
        stopTimer()
    }
}
