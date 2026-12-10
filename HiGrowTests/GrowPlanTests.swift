import Testing
@testable import HiGrow

@MainActor
struct GrowPlanTests {
    let plan = GrowPlan.kangkung

    @Test func everyTaskIDIsUnique() {
        let ids = plan.tasks.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func everyGrowDayHasTasks() {
        for day in GrowPlan.growDays {
            let tasks = plan.tasks.filter { $0.days.contains(day) }
            #expect(!tasks.isEmpty, "Day \(day) has no tasks")
        }
    }

    @Test func phasesHaveNoGapOrOverlap() {
        let phases = plan.phases
        for (previous, next) in zip(phases, phases.dropFirst()) {
            #expect(next.days.lowerBound == previous.days.upperBound + 1,
                    "\(previous.id) to \(next.id) has a gap or overlap")
        }
    }

    @Test func phasesCoverDayZeroTo28() {
        let growPhases = plan.phases.filter { $0.days.upperBound >= 0 }
        #expect(growPhases.first?.days.lowerBound == 0)
        #expect(growPhases.last?.days.upperBound == 28)
    }

    @Test func everyTaskStaysInsideItsPhase() {
        for phase in plan.phases {
            for task in phase.tasks {
                #expect(phase.days.contains(task.days.lowerBound) && phase.days.contains(task.days.upperBound),
                        "\(task.id) is outside \(phase.id)")
            }
        }
    }

    @Test func wordingMatchesOldChecklist() {
        let old = ChecklistData.persiapanAlat + ChecklistData.persiapanBenih
            + ChecklistData.faseSemai + ChecklistData.faseTumbuh
            + ChecklistData.faseRimbun + ChecklistData.fasePanen
        let texts = Set(plan.tasks.map(\.text))
        for item in old {
            #expect(texts.contains(item.desc), "Missing text: \(item.desc)")
        }
    }
}
