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

    var shortName: String {
        switch self {
        case .persiapanAlat:   return "Alat"
        case .persiapanBenih:  return "Benih"
        case .faseSemai:       return "Semai"
        case .faseTumbuh:      return "Tumbuh"
        case .faseRimbun:      return "Rimbun"
        case .fasePanen:       return "Panen"
        }
    }
    
    var steps: [PhaseStep] {
        switch self {
        case .persiapanAlat:
            return []
            
        case .persiapanBenih:
            return [
                PhaseStep(
                    number: 1,
                    title: "Bilas benih kangkung",
                    description: "Bilas benih kangkung sebanyak 2–3 kali.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 2,
                    title: "Rendam benih",
                    description: "Rendam benih selama 1 jam. Jika ada yang mengapung, buang.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 3,
                    title: "Bagi rockwool",
                    description: "Sembari menunggu, bagi rockwool menjadi kotak-kotak kecil berukuran ±2x2 cm",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 4,
                    title: "Basahi rockwool",
                    description: "Basahi rockwool sampai lembab (tidak sampai banjir).",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 5,
                    title: "Masukkan benih",
                    description: "Menggunakan pinset, masukkan 9 benih ke dalam satu petak rockwool.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 6,
                    title: "Posisikan benih",
                    description: "Letakkan rockwool ke atas keranjang baki.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 7,
                    title: "Diamkan benih",
                    description: "Diamkan di tempat gelap tanpa cahaya selama 24 jam.",
                    hasIllustration: false
                )
            ]
            
        case .faseSemai:
            return [
                PhaseStep(
                    number: 1,
                    title: "Isi air wadah",
                    description: "Isi air ke dalam wadah plastik.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 2,
                    title: "Pasang keranjang",
                    description: "Letakkan keranjang ke atas baki plastik yang sudah terisi air.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 3,
                    title: "Atur ketinggian air",
                    description: "Pastikan air hanya mengenai bagian dasar keranjang. Jika melebihi batas keranjang, kurangi airnya.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 4,
                    title: "Kenalkan matahari",
                    description: "Letakkan keranjang berisi bibit di tempat yang terkena sinar matahari tidak langsung (contoh: teras rumah, di dekat jendela).",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 5,
                    title: "Jaga kelembapan",
                    description: "Jaga kelembapan media tanam setiap hari.",
                    hasIllustration: false
                )
            ]
            
        case .faseTumbuh:
            return [
                PhaseStep(
                    number: 1,
                    title: "Siapkan air nutrisi",
                    description: "Siapkan air nutrisi tahap pertama: 500 PPM = 1 liter air + 3 ml AB Mix (Toleransi: ±50 PPM).",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 2,
                    title: "Ganti air wadah",
                    description: "Ganti air yang ada di wadah plastik dengan air nutrisi yang baru diracik tersebut.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 3,
                    title: "Atur jarak udara",
                    description: "Pastikan air mengenai akar dan ada jarak udara 2–5 cm antara permukaan air dan pangkal batang yang tidak terendam.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 4,
                    title: "Pantau kadar PPM",
                    description: "Pastikan kadar PPM tetap on point dan stabil sesuai target setiap harinya.",
                    hasIllustration: false
                )
            ]
            
        case .faseRimbun:
            return []
            
        case .fasePanen:
            return [
                PhaseStep(
                    number: 1,
                    title: "Siap dipanen",
                    description: "Kangkung kamu sudah siap dipanen! Kamu bisa panen sekarang atau menunggu hingga hari ke-28.",
                    hasIllustration: false
                ),
                PhaseStep(
                    number: 2,
                    title: "Opsi menunda panen",
                    description: "Jika ingin menunda panen, kamu bisa tetap menjaga nutrisi di 1.200 PPM = 1 liter air + 7 ml AB Mix, namun ini tidak wajib.",
                    hasIllustration: false
                )
            ]
        }
    }
}

struct PhaseStep: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let description: String
    let hasIllustration: Bool
}

protocol StepComponentItem {
    var number: Int { get }
    var title: String { get }
    var description: String { get }
}

extension PhaseStep: StepComponentItem {}
