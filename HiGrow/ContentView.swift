import SwiftUI

struct ContentView: View {
    @StateObject private var timerManager = TimerManager(title: "Rendam Benih", duration: 10)

    var body: some View {
        VStack(spacing: 24) {
            Text(timerManager.timer.title)
                .font(.headline)

            ZStack {
                Circle()
                    .stroke(Color.BrandPrimaryGreen.opacity(0.2), lineWidth: 12)
                    .frame(width: 150, height: 150)

                Circle()
                    .trim(from: 0, to: timerManager.timer.progress)
                    .stroke(Color.BrandPrimaryGreen, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .frame(width: 150, height: 150)
                    .rotationEffect(.degrees(-90))

                Text(timerManager.timer.formattedTime)
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.BrandPrimaryGreen)
            }

            HStack(spacing: 16) {
                Button {
                    timerManager.start()
                } label: {
                    Text("Start")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.BrandPrimaryGreen)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Button {
                    timerManager.pause()
                } label: {
                    Text("Pause")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.BrandAccentYellow)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Button {
                    timerManager.reset()
                } label: {
                    Text("Reset")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
