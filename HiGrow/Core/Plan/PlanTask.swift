import Foundation

/// How a task behaves on the plan (DECISIONS B3).
/// - `setup`: done once at the start of a phase.
/// - `daily`: repeats on each day of its range.
enum PlanTaskKind: String, Codable, Equatable {
    case setup
    case daily
}

/// One thing the grower has to do. Plain data, no UI.
/// `id` is fixed text, so editing the wording never changes the ID (B8).
struct PlanTask: Identifiable, Equatable {
    let id: String
    let kind: PlanTaskKind
    /// Days the task is shown. Day 0 = Fase Semai start. Negative = before Day 0.
    let days: ClosedRange<Int>
    let title: String?
    let text: String

    init(id: String, kind: PlanTaskKind, days: ClosedRange<Int>, title: String? = nil, text: String) {
        self.id = id
        self.kind = kind
        self.days = days
        self.title = title
        self.text = text
    }
}
