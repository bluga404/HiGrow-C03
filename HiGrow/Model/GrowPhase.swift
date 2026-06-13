//
//  GrowPhase.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 07/06/26.
//

import Foundation

enum GrowPhase: String, CaseIterable, Codable {
    case persiapanAlat   // Tool preparation
    case persiapanBenih  // Seed preparation — Day_Zero set here
    case faseSemai       // Day 0–7
    case faseTumbuh      // Day 8–14
    case faseRimbun      // Day 15–21
    case fasePanen       // Day 22–28

    var displayName: String {
        switch self {
        case .persiapanAlat:   return "Persiapan Alat"
        case .persiapanBenih:  return "Persiapan Benih"
        case .faseSemai:       return "Fase Semai"
        case .faseTumbuh:      return "Fase Tumbuh"
        case .faseRimbun:      return "Fase Rimbun"
        case .fasePanen:       return "Fase Panen"
        }
    }
}
