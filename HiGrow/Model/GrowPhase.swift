//
//  GrowPhase.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 07/06/26.
//

import Foundation

struct PhaseStep: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let description: String
}

protocol StepComponentItem {
    var number: Int { get }
    var title: String { get }
    var description: String { get }
}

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
                    description: "Bilas benih kangkung sebanyak 2–3 kali."
                ),
                PhaseStep(
                    number: 2,
                    title: "Rendam benih",
                    description: "Rendam benih selama 1 jam. Jika ada yang mengapung, buang.",
                    
                ),
                PhaseStep(
                    number: 3,
                    title: "Bagi rockwool",
                    description: "Sembari menunggu, bagi rockwool menjadi kotak-kotak kecil berukuran ±2x2 cm",
                    
                ),
                PhaseStep(
                    number: 4,
                    title: "Basahi rockwool",
                    description: "Basahi rockwool sampai lembab (tidak sampai banjir).",
                    
                ),
                PhaseStep(
                    number: 5,
                    title: "Masukkan benih",
                    description: "Menggunakan pinset, masukkan 9 benih ke dalam satu petak rockwool.",
                    
                ),
                PhaseStep(
                    number: 6,
                    title: "Posisikan benih",
                    description: "Letakkan rockwool ke atas keranjang baki.",
                    
                ),
                PhaseStep(
                    number: 7,
                    title: "Diamkan benih",
                    description: "Diamkan di tempat gelap tanpa cahaya selama 24 jam.",
                    
                )
            ]
            
        case .faseSemai:
            return [
                PhaseStep(
                    number: 1,
                    title: "Isi air wadah",
                    description: "Isi air ke dalam wadah plastik.",
                    
                ),
                PhaseStep(
                    number: 2,
                    title: "Pasang keranjang",
                    description: "Letakkan keranjang ke atas baki plastik yang sudah terisi air.",
                    
                ),
                PhaseStep(
                    number: 3,
                    title: "Atur ketinggian air",
                    description: "Pastikan air hanya mengenai bagian dasar keranjang. Jika melebihi batas keranjang, kurangi airnya.",
                    
                ),
                PhaseStep(
                    number: 4,
                    title: "Kenalkan matahari",
                    description: "Letakkan keranjang berisi bibit di tempat yang terkena sinar matahari tidak langsung (contoh: teras rumah, di dekat jendela).",
                    
                ),
                PhaseStep(
                    number: 5,
                    title: "Jaga kelembapan",
                    description: "Jaga kelembapan media tanam setiap hari.",
                    
                )
            ]
            
        case .faseTumbuh:
            return [
                PhaseStep(
                    number: 1,
                    title: "Siapkan air nutrisi",
                    description: "Siapkan air nutrisi tahap pertama: 500 PPM = 1 liter air + 3 ml AB Mix (Toleransi: ±50 PPM).",
                    
                ),
                PhaseStep(
                    number: 2,
                    title: "Ganti air wadah",
                    description: "Ganti air yang ada di wadah plastik dengan air nutrisi yang baru diracik tersebut.",
                    
                ),
                PhaseStep(
                    number: 3,
                    title: "Atur jarak udara",
                    description: "Pastikan air mengenai akar dan ada jarak udara 2–5 cm antara permukaan air dan pangkal batang yang tidak terendam.",
                    
                ),
                PhaseStep(
                    number: 4,
                    title: "Pantau kadar PPM",
                    description: "Pastikan kadar PPM tetap on point dan stabil sesuai target setiap harinya.",
                    
                )
            ]
            
        case .faseRimbun:
            return [
                PhaseStep(
                    number: 1,
                    title: "Siapkan air nutrisi",
                    description: "Siapkan air nutrisi tahap kedua: 800 PPM = 1 liter air + 5 ml AB Mix (Toleransi: ±50 PPM).",
                    
                ),
                PhaseStep(
                    number: 2,
                    title: "Ganti air wadah",
                    description: "Ganti air yang ada di wadah plastik dengan air nutrisi yang baru diracik tersebut.",
                    
                ),
                PhaseStep(
                    number: 3,
                    title: "Atur jarak udara",
                    description: "Pastikan air mengenai akar dan ada jarak udara 2–5 cm antara permukaan air dan pangkal batang yang tidak terendam.",
                    
                ),
                PhaseStep(
                    number: 4,
                    title: "Pantau kadar PPM",
                    description: "Pastikan kadar PPM tetap on point dan stabil sesuai target setiap harinya.",
                    
                )
            ]
            
        case .fasePanen:
            return [
                PhaseStep(
                    number: 1,
                    title: "Tanaman siap dipanen",
                    description: "Kangkung kamu sudah siap dipanen! Kamu bisa panen sekarang atau menunggu hingga hari ke-28.",
                    
                ),
                PhaseStep(
                    number: 2,
                    title: "Opsi menunda panen",
                    description: "Jika ingin menunda panen, kamu bisa tetap menjaga nutrisi di 1.200 PPM = 1 liter air + 7 ml AB Mix, namun ini tidak wajib.",
                    
                ),
                PhaseStep(
                    number: 3,
                    title: "Ganti air wadah",
                    description: "Ganti air yang ada di wadah plastik dengan air nutrisi yang baru diracik tersebut.",
                    
                ),
                PhaseStep(
                    number: 4,
                    title: "Atur jarak udara",
                    description: "Pastikan air mengenai akar dan ada jarak udara 2–5 cm antara permukaan air dan pangkal batang yang tidak terendam.",
                    
                ),
                PhaseStep(
                    number: 5,
                    title: "Pantau kadar PPM",
                    description: "Pastikan kadar PPM tetap on point dan stabil sesuai target setiap harinya.",
                    
                )
            ]
        }
    }

    var checklistTemplates: [ChecklistTemplate] {
        switch self {
            case .persiapanAlat:
                return [
                    ChecklistTemplate(imageName: "apple.meditate", title: "Benih Kangkung", description: "Benih berkualitas tinggi dengan daya tumbuh di atas 80%"),
                    ChecklistTemplate(imageName: "Bitmap", title: "Media Tanam", description: "Rockwool yang dipotong dadu ukuran 2 x 2 cm"),
                    ChecklistTemplate(imageName: "Bitmap", title: "Keranjang", description: "Baki keranjang plastik berlubang kecil untuk sirkulasi air"),
                    ChecklistTemplate(imageName: "Bitmap", title: "Wadah Air", description: "Baki plastik tanpa lubang sebagai penampung air di bawah keranjang"),
                    ChecklistTemplate(imageName: "Bitmap", title: "Pinset", description: "Untuk memindahkan benih kangkung ke lubang tanam rockwool"),
                    ChecklistTemplate(imageName: "Bitmap", title: "Air Bersih", description: "Air biasa (bukan nutrisi) dengan pH netral (6.0 - 7.0)")
                ]

            case .persiapanBenih:
                return [
                    ChecklistTemplate(imageName: nil, title: "Nutrisi", description: "Nutrisi AB Mix khusus sayuran daun untuk fase pertumbuhan"),
                    ChecklistTemplate(imageName: nil, title: "Rockwool", description: "Rockwool yang sudah dilubangi (9 lubang per dadu) dan dibasahi"),
                    ChecklistTemplate(imageName: nil, title: "Wadah Rendam", description: "Wadah kecil untuk merendam benih guna memicu perkecambahan"),
                    ChecklistTemplate(imageName: nil, title: "Air Bersih", description: "Air untuk merendam benih"),
                    ChecklistTemplate(imageName: nil, title: "Pinset", description: "Alat bantu meletakkan benih ke dalam setiap lubang rockwool")
                ]

            case .faseSemai:
                return [
                    ChecklistTemplate(imageName: nil, title: "Benih Kangkung", description: "Benih yang sudah pecah (sprout) dan siap dikenakan sinar matahari"),
                    ChecklistTemplate(imageName: nil, title: "Media Tanam", description: "Rockwool yang dijaga kelembapannya agar tidak kering"),
                    ChecklistTemplate(imageName: nil, title: "Keranjang", description: "Wadah pembesaran semaian agar akar mulai tumbuh ke bawah"),
                    ChecklistTemplate(imageName: nil, title: "Wadah Air", description: "Tempat menampung air dasar tanpa nutrisi di awal semai"),
                    ChecklistTemplate(imageName: nil, title: "Air Bersih", description: "Air untuk menjaga rockwool tetap basah sebelum akar menyentuh air bawah")
                ]

            case .faseTumbuh:
                return [
                    ChecklistTemplate(imageName: nil, title: "Air Nutrisi", description: "Larutan AB Mix dengan kepekatan awal sekitar 400 - 600 PPM"),
                    ChecklistTemplate(imageName: nil, title: "TDS / PPM Meter", description: "Alat untuk mengukur dan memastikan kepekatan nutrisi air sesuai"),
                    ChecklistTemplate(imageName: nil, title: "Wadah Air", description: "Baki penampung yang diisi larutan nutrisi hingga menyentuh dasar rockwool"),
                    ChecklistTemplate(imageName: nil, title: "Akar Tanaman", description: "Pastikan akar sudah menembus keranjang dan terendam air nutrisi")
                ]

            case .faseRimbun:
                return [
                    ChecklistTemplate(imageName: nil, title: "Pemantauan Daun", description: "Periksa gejala daun menguning atau hama; pastikan daun hijau segar"),
                    ChecklistTemplate(imageName: nil, title: "Air Nutrisi", description: "Tingkatkan kepekatan nutrisi menjadi 800 - 1000 PPM seiring pertumbuhan"),
                    ChecklistTemplate(imageName: nil, title: "Wadah Air", description: "Pantau volume air; kangkung rimbun menyerap air lebih cepat")
                ]

            case .fasePanen:
                return [
                    ChecklistTemplate(imageName: nil, title: "Pisau/Gunting", description: "Alat tajam dan bersih untuk memotong kangkung di atas akar (sisakan 2 cm)"),
                    ChecklistTemplate(imageName: nil, title: "Keranjang Panen", description: "Wadah bersih untuk menampung hasil panen kangkung segar"),
                    ChecklistTemplate(imageName: nil, title: "Tanaman Siap Panen", description: "Kangkung berumur 21-25 hari setelah semai dengan tinggi optimal")
                ]
            }
    }
}

extension PhaseStep: StepComponentItem {}

extension GrowPhase {
    var dayRange: ClosedRange<Int>? {
        switch self {
        case .faseSemai:
            return 0...7
        case .faseTumbuh:
            return 8...14
        case .faseRimbun:
            return 15...21
        case .fasePanen:
            return 22...28
        default:
            return nil
        }
    }

    var dayLabel: String {
        guard let dayRange else { return "" }
        return "Hari \(dayRange.lowerBound)-\(dayRange.upperBound)"
    }

    static func phase(for day: Int) -> GrowPhase? {
        allCases.first { $0.dayRange?.contains(day) == true }
    }
}
