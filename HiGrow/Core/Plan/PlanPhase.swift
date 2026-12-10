import Foundation

/// A block of days in the plan, with its tasks. Plain data, no UI.
struct PlanPhase: Identifiable, Equatable {
    let id: String
    let name: String
    /// Day 0 = Fase Semai start. Negative = before Day 0.
    let days: ClosedRange<Int>
    let tasks: [PlanTask]
}
