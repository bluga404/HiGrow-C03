import Foundation

/// Nutrient targets in ppm (D3).
enum PPMTarget: Int, CaseIterable {
    case semai = 500
    case rimbun = 800
    case panen = 1200

    var ppm: Int { rawValue }
}

/// What to do after a TDS reading.
enum PPMAdvice: Equatable {
    /// Add this many ml of A and the same of B ("tambah air" is not needed).
    case add(mlA: Double, mlB: Double)
    /// The reading is within tolerance of the target. Add nothing.
    case onTarget
    /// The reading is above target. Add plain water ("tambah air").
    case addWater
    /// Liters is zero or negative, so there is nothing to calculate.
    case invalidLiters
}

/// Pure dose rule (D3): about 2.5 ml of A and 2.5 ml of B per liter gives about 500 ppm,
/// so each ppm needs 0.005 ml of each per liter. Other targets scale the same way.
/// No UI, no storage.
struct PPMCalculator {
    /// ml of A (and of B) per liter for each ppm: 2.5 ml / 500 ppm.
    static let mlPerLiterPerPPM = 2.5 / 500
    /// A reading within this many ppm of the target counts as on target.
    static let tolerance = 50

    let reading: Int
    let liters: Double
    let target: PPMTarget

    init(reading: Int, liters: Double, target: PPMTarget) {
        self.reading = reading
        self.liters = liters
        self.target = target
    }

    var advice: PPMAdvice {
        guard liters > 0, liters.isFinite else { return .invalidLiters }
        let gap = target.ppm - reading
        if gap < -Self.tolerance { return .addWater }
        if abs(gap) <= Self.tolerance { return .onTarget }
        let ml = Self.roundedToTenth(Double(gap) * Self.mlPerLiterPerPPM * liters)
        return .add(mlA: ml, mlB: ml)
    }

    private static func roundedToTenth(_ value: Double) -> Double {
        (value * 10).rounded() / 10
    }
}
