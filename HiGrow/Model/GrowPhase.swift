//
//  GrowPhase.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 07/06/26.
//

import Foundation

// kebutuhan penggunaan codable
enum GrowPhase: String, CaseIterable, Codable, Identifiable {
    case persiapanAlat   // Tool preparation
    case persiapanBenih  // Seed preparation — Day_Zero set here
    case faseSemai       // Day 0–7
    case faseTumbuh      // Day 8–14
    case faseRimbun      // Day 15–21
    case fasePanen       // Day 22–28

    var id: String { rawValue }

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

    var summaryTip: TipCardModel {
        switch self {
        case .persiapanAlat:
            return TipCardModel(
                title: "Tips Persiapan Alat",
                subtitle: "Sebelum Memulai",
                description: "Pastikan semua alat dan bahan sudah siap sebelum memulai. Kualitas benih dan rockwool sangat mempengaruhi hasil akhir.",
                imageName: nil
            )
        case .persiapanBenih:
            return TipCardModel(
                title: "Tips Persiapan Benih",
                subtitle: "Kunci Keberhasilan",
                description: "Benih yang direndam dengan benar akan memiliki tingkat kecambah lebih tinggi. Pastikan suhu air tetap stabil selama perendaman.",
                imageName: nil
            )
        case .faseSemai:
            return TipCardModel(
                title: "Tips Fase Semai",
                subtitle: "Perhatikan Kelembapan",
                description: "Jaga kelembapan rockwool tetap lembab namun tidak tergenang. Sinar matahari tidak langsung sangat penting pada fase ini.",
                imageName: nil
            )
        case .faseTumbuh:
            return TipCardModel(
                title: "Tips Fase Tumbuh",
                subtitle: "Nutrisi yang Tepat",
                description: "Pemantauan PPM secara rutin sangat penting. Pastikan nutrisi tercampur merata dan suhu air tetap stabil.",
                imageName: nil
            )
        case .faseRimbun:
            return TipCardModel(
                title: "Tips Fase Rimbun",
                subtitle: "Peningkatan Nutrisi",
                description: "Pada fase ini, tanaman membutuhkan nutrisi lebih banyak. Pastikan pergantian air nutrisi dilakukan tepat waktu.",
                imageName: nil
            )
        case .fasePanen:
            return TipCardModel(
                title: "Tips Fase Panen",
                subtitle: "Waktu yang Tepat",
                description: "Kangkung sudah bisa dipanen saat tinggi mencapai 20-25 cm. Panen di pagi hari untuk hasil yang lebih segar.",
                imageName: nil
            )
        }
    }

    var dayRange: String {
        switch self {
        case .persiapanAlat:   return "Persiapan"
        case .persiapanBenih:  return "Hari 0"
        case .faseSemai:       return "Hari 0-7"
        case .faseTumbuh:      return "Hari 8-14"
        case .faseRimbun:      return "Hari 15-21"
        case .fasePanen:       return "Hari 22-28"
        }
    }
}
