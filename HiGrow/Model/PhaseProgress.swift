//
//  PhaseProgress.swift
//  HiGrow
//
//  Created by Jon on 14/06/26.
//

import Foundation

struct PhaseProgress {
    let phase: GrowPhase
    let totalItems: Int
    let checkedCount: Int

    var progress: Double {
        guard totalItems > 0 else { return 0 }
        return Double(checkedCount) / Double(totalItems)
    }

    var isComplete: Bool {
        checkedCount == totalItems
    }

    init(phase: GrowPhase, checkedItems: Set<UUID>) {
        self.phase = phase
        let items = phase.checklistItems
        self.totalItems = items.count
        self.checkedCount = items.filter { checkedItems.contains($0.id) }.count
    }

    init(phase: GrowPhase, totalItems: Int, checkedCount: Int) {
        self.phase = phase
        self.totalItems = totalItems
        self.checkedCount = checkedCount
    }
}

extension GrowPhase {
    var checklistItems: [checklistTodo] {
        switch self {
        case .persiapanAlat:  return ChecklistData.persiapanAlat
        case .persiapanBenih: return ChecklistData.persiapanBenih
        case .faseSemai:      return ChecklistData.faseSemai
        case .faseTumbuh:     return ChecklistData.faseTumbuh
        case .faseRimbun:     return ChecklistData.faseRimbun
        case .fasePanen:      return ChecklistData.fasePanen
        }
    }
}
