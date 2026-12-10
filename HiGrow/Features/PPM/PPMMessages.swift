import Foundation

/// The words the PPM helper shows (no UI). All Indonesian.
enum PPMMessages {
    /// "Tambah 1.5 ml A + B", "Tambah air", or "Sudah pas".
    static func headline(for advice: PPMAdvice) -> String {
        switch advice {
        case .add(let mlA, _): return "Tambah \(ml(mlA)) ml A + B"
        case .addWater: return "Tambah air"
        case .onTarget: return "Sudah pas"
        case .invalidLiters: return "Isi jumlah air dulu"
        }
    }

    static func detail(for advice: PPMAdvice) -> String {
        switch advice {
        case .add: return "Masukkan sejumlah ini untuk larutan A dan untuk larutan B. Aduk, lalu ukur lagi."
        case .addWater: return "Nutrisi terlalu pekat. Tambah air bersih, aduk, lalu ukur lagi."
        case .onTarget: return "Nutrisi sudah di target. Tidak perlu menambah apa-apa."
        case .invalidLiters: return "Jumlah air harus lebih dari 0 liter."
        }
    }

    static func problem(_ problem: PPMInput.Problem) -> String {
        switch problem {
        case .emptyReading: return "Isi hasil TDS meter dulu."
        case .emptyLiters: return "Isi jumlah air dulu."
        case .readingNotANumber: return "Hasil TDS meter harus berupa angka bulat, misalnya 480."
        case .litersNotANumber: return "Jumlah air harus berupa angka, misalnya 1,5."
        case .readingOutOfRange: return "Hasil TDS meter harus antara 0 dan \(PPMInput.maxReading) ppm."
        case .zeroLiters: return "Jumlah air harus lebih dari 0 liter."
        case .litersTooLarge: return "Jumlah air terlalu besar. Maksimal \(Int(PPMInput.maxLiters)) liter."
        }
    }

    /// 1.5 -> "1.5", 5.0 -> "5".
    static func ml(_ value: Double) -> String {
        value == value.rounded() ? String(Int(value)) : String(format: "%.1f", value)
    }
}
