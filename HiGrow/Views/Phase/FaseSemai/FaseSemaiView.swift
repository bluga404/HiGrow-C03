import SwiftUI

enum SemaiDay: Equatable {
    case dayZero
    case locked
    case dayOneToSix(Int)
    case daySeven
    case completed
}

struct FaseSemaiView: View {
    @AppStorage("semaiStartDate") private var startDate: Double = 0
    @AppStorage("semaiLastCompletedDay") private var lastCompletedDay: Int = -1
    @AppStorage("globalStartDate") private var globalStartDate: Double = 0

    @State private var currentDay: SemaiDay = .dayZero
    @State private var checkedDayZero = Set<UUID>()
    @State private var checkedDayOneToSix = Set<UUID>()
    @State private var checkedDaySeven = Set<UUID>()
    @State private var timerManager: TimerManager?
    @State private var showReminder = false

    private let dayDuration: TimeInterval = 10

    private var calculatedDay: Int {
        guard startDate > 0 else { return 0 }
        let elapsed = Date().timeIntervalSince1970 - startDate
        return Int(elapsed / dayDuration)
    }

    private var globalDay: Int {
        guard globalStartDate > 0 else { return 0 }
        let elapsed = Date().timeIntervalSince1970 - globalStartDate
        return Int(elapsed / dayDuration) + 1
    }

    private var timeUntilNextDay: TimeInterval {
        guard startDate > 0 else { return dayDuration }
        let elapsed = Date().timeIntervalSince1970 - startDate
        let progress = elapsed.truncatingRemainder(dividingBy: dayDuration)
        return dayDuration - progress
    }

    private var daysCompleted: Int {
        switch currentDay {
        case .completed: return 8
        case .daySeven: return 7
        case .dayOneToSix(let day): return day
        case .locked: return lastCompletedDay + 1
        case .dayZero: return 0
        }
    }

    private func restoreState() {
        guard startDate > 0 else {
            currentDay = .dayZero
            return
        }
        let day = calculatedDay
        switch day {
        case 0: currentDay = .dayZero
        case 1...6: currentDay = .dayOneToSix(day)
        case 7: currentDay = .daySeven
        default: currentDay = .completed
        }
    }

    private func startTimerAndLock() {
        let manager = TimerManager(
            title: "Menuju hari berikutnya",
            duration: timeUntilNextDay
        )
        timerManager = manager
        currentDay = .locked
        manager.start()
    }

    private func advanceToNextDay() {
        timerManager = nil
        let nextDay = lastCompletedDay + 1
        lastCompletedDay = nextDay

        switch nextDay {
        case 0: currentDay = .dayZero
        case 1...6:
            checkedDayOneToSix = Set<UUID>()
            currentDay = .dayOneToSix(nextDay)
        case 7: currentDay = .daySeven
        default: currentDay = .completed
        }
    }

    private func resetPhase() {
        startDate = 0
        lastCompletedDay = -1
        currentDay = .dayZero
        checkedDayZero = Set<UUID>()
        checkedDayOneToSix = Set<UUID>()
        checkedDaySeven = Set<UUID>()
        timerManager = nil
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    HStack{
                        VStack(alignment: .leading){
                            Text("Tanaman Aktif")
                                .foregroundStyle(Color.NeutralDisabledText)
                                .font(.BodyMedium)
                                .padding(.bottom, 1)
                            Text("Hari ke - \(globalDay)")
                                .foregroundStyle(Color.NeutralPrimaryBlack)
                                .font(.BodyLarge)
                        }
                        Spacer()
                        
                        Button {
                            showReminder = true
                        } label: {
                            Image(systemName: "bell")
                                .font(.system(size: 24))
                                .foregroundColor(.NeutralPrimaryBlack)
                        }
                    }
//                    HStack {
//                        Spacer()
//
//                        Button("Reset") {
//                            resetPhase()
//                        }
//                        .font(.caption)
//                        .foregroundColor(.red)
//                    }

                    Image(.mascotHiGrowBenih2)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 240)

                    dayProgressView

                    phaseContent
                }
                .padding(.horizontal)
            }

            bottomButton
                .padding(.horizontal)
                .padding(.vertical, 16)
                .background(Color(.systemBackground))
        }
        .onAppear {
            restoreState()
        }
        .animation(.easeInOut, value: currentDay)
        .sheet(isPresented: $showReminder) {
            ReminderModal(
                title: "Atur Pengingat",
                isPresented: $showReminder
            )
        }
    }

    private var dayProgressView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Fase Semai")
                    .font(.BodyMediumSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                Spacer()

                Text("\(daysCompleted)/8 selesai")
                    .font(.BodyMediumSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.NeutralDisabledBackground)
                        .frame(height: 10)

                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.BrandPrimaryGreen)
                        .frame(width: geometry.size.width * min(max(Double(daysCompleted) / 8.0, 0), 1), height: 10)
                        .animation(.easeInOut(duration: 0.3), value: daysCompleted)
                }
            }
            .frame(height: 10)
        }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch currentDay {
        case .dayZero:
            VStack(alignment: .leading, spacing: 12) {
                SemaiDayZero(
                    items: Array(ChecklistData.faseSemai[0...3]),
                    checkedItems: $checkedDayZero
                )
            }

        case .locked:
            if let manager = timerManager {
                VStack(spacing: 16) {
                    Text("Menunggu hari berikutnya...")
                        .font(.headline)
                        .foregroundColor(Color.NeutralPrimaryBlack)

                    TimerComponent(manager: manager)
                        .onReceive(manager.$timer) { timer in
                            if !timer.isRunning && timer.remainingTime == 0 {
                                advanceToNextDay()
                            }
                        }
                }
                .padding()
            }

        case .dayOneToSix:
            VStack(alignment: .leading, spacing: 12) {
                SemaiDayOneToSix(
                    items: Array(ChecklistData.faseSemai[4..<5]),
                    checkedItems: $checkedDayOneToSix
                )
            }

        case .daySeven:
            VStack(alignment: .leading, spacing: 12) {
                SemaiDaySeven(
                    items: Array(ChecklistData.faseSemai[4...5]),
                    checkedItems: $checkedDaySeven
                )
            }

        case .completed:
            EmptyView()
        }
    }

    @ViewBuilder
    private var bottomButton: some View {
        switch currentDay {
        case .dayZero:
                        Button("Mulai Perjalanan!") {
                                globalStartDate = Date().timeIntervalSince1970
                                startDate = Date().timeIntervalSince1970
                                lastCompletedDay = 0
                                startTimerAndLock()
                            }
            .primaryButton(isEnabled: checkedDayZero.count == 4)

        case .dayOneToSix:
            Button("Selesai") {
                lastCompletedDay = calculatedDay
                startTimerAndLock()
            }
            .primaryButton(isEnabled: checkedDayOneToSix.count == 1)

        case .daySeven:
            Button("Selesai") {
                currentDay = .completed
            }
            .primaryButton(isEnabled: checkedDaySeven.count == 2)

        case .locked, .completed:
            EmptyView()
        }
    }
}

#Preview {
    FaseSemaiView()
}
