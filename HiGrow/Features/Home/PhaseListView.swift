import SwiftUI

/// The phase list behind "Lihat semua fase". Shows where the plan is. It does not hold grow state:
/// the current day comes from `GrowStore`.
struct PhaseListView: View {
    let store: GrowStore

    var body: some View {
        let phases = store.plan.phases
        let day = store.dayNumber ?? Self.dayBeforeStart

        VStack(alignment: .leading, spacing: 16) {
            Text("Semua Fase")
                .font(.HeadingMedium)
                .foregroundStyle(Color.BrandPrimaryGreen)
                .padding(.top, 24)

            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(phases.enumerated()), id: \.element.id) { index, phase in
                        PhaseCardComponent(
                            title: phase.name,
                            subtitle: subtitle(phase),
                            state: state(phase, day: day),
                            index: index + 1,
                            isLast: index == phases.count - 1
                        )
                    }
                }
            }
        }
        .padding(.horizontal)
    }

    /// Before a batch has Day 0, the first phase is the active one.
    private static let dayBeforeStart = -3

    private func subtitle(_ phase: PlanPhase) -> String {
        if phase.days.upperBound < 0 { return "Persiapan" }
        return "Hari \(phase.days.lowerBound)-\(phase.days.upperBound)"
    }

    private func state(_ phase: PlanPhase, day: Int) -> PhaseState {
        if phase.days.upperBound < day { return .completed }
        if phase.days.contains(day) { return .active }
        if store.dayNumber == nil && phase.id == store.plan.phases.first?.id { return .active }
        return .locked
    }
}
