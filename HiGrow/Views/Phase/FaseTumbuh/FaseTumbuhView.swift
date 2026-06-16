import SwiftUI

enum TumbuhDay: Equatable {
    case dayZero
    case locked
    case daily(Int)
    case completed
}

struct FaseTumbuhView: View {
    var onComplete: (() -> Void)?

    @AppStorage("tumbuhStartDate") private var startDate: Double = 0
    @AppStorage("tumbuhLastCompletedDay") private var lastCompletedDay: Int = -1

    @State private var currentDay: TumbuhDay = .dayZero
    @PersistedSet("tumbuh_checkedDayZero") var checkedDayZero = Set<UUID>()
    @PersistedSet("tumbuh_checkedDaily") var checkedDaily = Set<UUID>()
    @State private var timerManager: TimerManager?

    private var dayZeroIds: Set<UUID> { Set(ChecklistData.faseTumbuh[0...2].map { $0.id }) }
    private var dailyIds: Set<UUID> { Set(ChecklistData.faseTumbuh[3...4].map { $0.id }) }

    private let dayOrdinals = ["", "Pertama", "Kedua", "Ketiga", "Keempat", "Kelima", "Keenam", "Ketujuh", "Kedelapan", "Kesembilan", "Kesepuluh", "Kesebelas", "Kedua Belas", "Ketiga Belas", "Keempat Belas"]

    private let dayDuration: TimeInterval = 5

    private var totalChecked: Int {
        let dayZeroDone = checkedDayZero.count
        switch currentDay {
        case .dayZero:
            return dayZeroDone
        case .locked:
            if lastCompletedDay >= 6 {
                return dayZeroDone + 6 * 2 + checkedDaily.count
            }
            return dayZeroDone + lastCompletedDay * 2
        case .daily(let day):
            return dayZeroDone + (day - 1) * 2 + checkedDaily.count
        case .completed:
            return 15
        }
    }

    private func restoreState() {
        guard startDate > 0 else {
            currentDay = .dayZero
            return
        }
        let day = lastCompletedDay
        switch day {
        case -1, 0: currentDay = .dayZero
        case 1...6: currentDay = .daily(day)
        default: currentDay = .completed
        }
    }

    private func startTimerAndLock() {
        let manager = TimerManager(
            title: "Menuju hari berikutnya",
            duration: dayDuration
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
            checkedDaily = Set<UUID>()
            currentDay = .daily(nextDay)
        default:
            currentDay = .completed
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    Image(.mascotHiGrowTumbuh)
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
            checkedDayZero = checkedDayZero.intersection(dayZeroIds)
            checkedDaily = checkedDaily.intersection(dailyIds)
        }
        .animation(.easeInOut, value: currentDay)
    }

    private var dayProgressView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Fase Tumbuh")
                    .font(.BodyMediumSemibold)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                Spacer()

                Text("\(totalChecked)/15 selesai")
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
                        .frame(width: geometry.size.width * min(max(Double(totalChecked) / 15.0, 0), 1), height: 10)
                        .animation(.easeInOut(duration: 0.3), value: totalChecked)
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
                TumbuhSetup(
                    items: Array(ChecklistData.faseTumbuh[0...2]),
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

        case .daily:
            VStack(alignment: .leading, spacing: 12) {
                TumbuhDaily(
                    items: Array(ChecklistData.faseTumbuh[3...4]),
                    checkedItems: $checkedDaily
                )
            }

        case .completed:
            NavigationLink(value: GrowPhase.faseRimbun) {
                EmptyView()
            }
            .hidden()
        }
    }

    @ViewBuilder
    private var bottomButton: some View {
        switch currentDay {
        case .dayZero:
            Button("Lanjut ke Hari Kesembilan") {
                startDate = Date().timeIntervalSince1970
                lastCompletedDay = 1
                currentDay = .daily(1)
            }
            .primaryButton(isEnabled: ChecklistData.faseTumbuh[0...2].allSatisfy { checkedDayZero.contains($0.id) })

        case .daily(let day):
            if day == 6 {
                let allChecked = ChecklistData.faseTumbuh[3...4].allSatisfy { checkedDaily.contains($0.id) }
                if allChecked {
                    Button("Mulai Fase Rimbun") {
                        onComplete?()
                    }
                    .primaryButton()
                } else {
                    Button("Mulai Fase Rimbun") { }
                        .primaryButton(isEnabled: false)
                }
            } else {
                Button("Lanjut ke Hari \(dayOrdinals[day + 8])") {
                    lastCompletedDay = day
                    startTimerAndLock()
                }
                .primaryButton(isEnabled: ChecklistData.faseTumbuh[3...4].allSatisfy { checkedDaily.contains($0.id) })
            }

        case .locked, .completed:
            EmptyView()
        }
    }
}

#Preview {
    FaseTumbuhView()
}
