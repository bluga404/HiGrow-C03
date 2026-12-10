import Foundation

/// Turns what the user typed into numbers, or says what is wrong (no UI).
enum PPMInput: Equatable {
    case valid(reading: Int, liters: Double)
    case invalid(Problem)

    enum Problem: Equatable {
        case emptyReading
        case emptyLiters
        case readingNotANumber
        case litersNotANumber
        /// Below 0 or above `maxReading`.
        case readingOutOfRange
        /// Zero or below.
        case zeroLiters
        case litersTooLarge
    }

    /// Highest reading accepted, in ppm. Home TDS meters rarely show more.
    static let maxReading = 5000
    /// Largest container accepted, in liters.
    static let maxLiters = 100.0

    /// `reading` is whole ppm. `liters` may use a comma or a dot ("1,5" or "1.5").
    static func parse(reading: String, liters: String) -> PPMInput {
        let readingText = reading.trimmingCharacters(in: .whitespaces)
        let litersText = liters.trimmingCharacters(in: .whitespaces)

        guard !readingText.isEmpty else { return .invalid(.emptyReading) }
        guard !litersText.isEmpty else { return .invalid(.emptyLiters) }

        guard let ppm = Int(readingText) else { return .invalid(.readingNotANumber) }
        guard (0...maxReading).contains(ppm) else { return .invalid(.readingOutOfRange) }

        let normalized = litersText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value.isFinite else { return .invalid(.litersNotANumber) }
        guard value > 0 else { return .invalid(.zeroLiters) }
        guard value <= maxLiters else { return .invalid(.litersTooLarge) }

        return .valid(reading: ppm, liters: value)
    }
}

extension PPMTarget {
    /// The target for a plan phase. Nil where no nutrient is used (preparation and Fase Semai).
    static func forPhase(id: String) -> PPMTarget? {
        switch id {
        case "tumbuh": return .semai   // 500 ppm
        case "rimbun": return .rimbun  // 800 ppm
        case "panen": return .panen    // 1,200 ppm
        // "Panen lagi" (B5): 800 ppm first, then 1,200 ppm.
        case "regrowTunas": return .rimbun
        case "regrowRimbun", "regrowPanen": return .panen
        default: return nil
        }
    }
}
