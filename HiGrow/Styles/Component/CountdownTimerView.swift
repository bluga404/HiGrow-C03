//
//  CountdownTimerView.swift
//  HiGrow
//
//  Created by Jon on 08/06/26.
//

import SwiftUI

struct CountdownTimerView: View {
    let totalHours: Int
    let totalSeconds: Int
    let width: CGFloat
    let height: CGFloat
    let onComplete: (() -> Void)?

    @State private var remaining: Int
    @State private var timer: Timer?

    private var progress: CGFloat {
        guard totalSeconds > 0 else { return 0 }
        return CGFloat(remaining) / CGFloat(totalSeconds)
    }

    private var timeString: String {
        let hours = remaining / 3600
        let minutes = (remaining % 3600) / 60
        return String(format: "%02d:%02d", hours, minutes)
    }

    init(TotalHours: Int, Width: CGFloat, Height: CGFloat, onComplete: (() -> Void)? = nil) {
        self.totalHours = TotalHours
        self.totalSeconds = self.totalHours * 3600
        self._remaining = State(initialValue: self.totalHours * 3600)
        self.width = Width
        self.height = Height
        self.onComplete = onComplete
    }
    
    init(TotalSeconds: Int, Width: CGFloat, Height: CGFloat, onComplete: (() -> Void)? = nil) {
        self.totalHours = 0
        self.totalSeconds = TotalSeconds
        self._remaining = State(initialValue: TotalSeconds)
        self.width = Width
        self.height = Height
        self.onComplete = onComplete
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.NeutralDisabledBackground, lineWidth: 12)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.BrandPrimaryGreen, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))

            Text(timeString)
                .font(.HeadingLarge)
                .foregroundStyle(Color.BrandPrimaryGreen)
                .monospacedDigit()
        }
        .frame(width: width, height: height)
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
    }

    private func startTimer() {
        let timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            DispatchQueue.main.async {
                if remaining > 0 {
                    remaining -= 1
                } else {
                    stopTimer()
                    onComplete?()
                }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

#Preview {
    CountdownTimerView(TotalHours: 1, Width: 150, Height: 150)
}
