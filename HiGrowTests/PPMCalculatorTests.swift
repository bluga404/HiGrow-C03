import Testing
@testable import HiGrow

@MainActor
struct PPMCalculatorTests {
    @Test func fiveHundredTargetFromPlainWater() {
        // 2.5 ml of A and of B per liter.
        let advice = PPMCalculator(reading: 0, liters: 1, target: .semai).advice
        #expect(advice == .add(mlA: 2.5, mlB: 2.5))
        #expect(PPMCalculator(reading: 0, liters: 2, target: .semai).advice == .add(mlA: 5.0, mlB: 5.0))
    }

    @Test func eightHundredTargetScales() {
        #expect(PPMCalculator(reading: 0, liters: 1, target: .rimbun).advice == .add(mlA: 4.0, mlB: 4.0))
    }

    @Test func twelveHundredTargetScales() {
        #expect(PPMCalculator(reading: 0, liters: 1, target: .panen).advice == .add(mlA: 6.0, mlB: 6.0))
    }

    @Test func partialTopUpAddsOnlyTheGap() {
        // 300 -> 500 ppm in 2 liters: 200 ppm * 0.005 * 2 = 2.0 ml each.
        #expect(PPMCalculator(reading: 300, liters: 2, target: .semai).advice == .add(mlA: 2.0, mlB: 2.0))
    }

    @Test func readingTooHighSaysAddWater() {
        #expect(PPMCalculator(reading: 700, liters: 1, target: .semai).advice == .addWater)
        #expect(PPMCalculator(reading: 1000, liters: 3, target: .rimbun).advice == .addWater)
    }

    @Test func readingAtTargetAddsNothing() {
        #expect(PPMCalculator(reading: 500, liters: 1, target: .semai).advice == .onTarget)
        #expect(PPMCalculator(reading: 800, liters: 2, target: .rimbun).advice == .onTarget)
        #expect(PPMCalculator(reading: 1200, liters: 1, target: .panen).advice == .onTarget)
    }

    @Test func toleranceOfFiftyPPMCountsAsOnTarget() {
        #expect(PPMCalculator(reading: 450, liters: 1, target: .semai).advice == .onTarget)
        #expect(PPMCalculator(reading: 550, liters: 1, target: .semai).advice == .onTarget)
        #expect(PPMCalculator(reading: 551, liters: 1, target: .semai).advice == .addWater)
        #expect(PPMCalculator(reading: 449, liters: 1, target: .semai).advice == .add(mlA: 0.3, mlB: 0.3))
    }

    @Test func zeroOrNegativeLitersIsInvalid() {
        #expect(PPMCalculator(reading: 0, liters: 0, target: .semai).advice == .invalidLiters)
        #expect(PPMCalculator(reading: 0, liters: -1, target: .semai).advice == .invalidLiters)
        #expect(PPMCalculator(reading: 900, liters: 0, target: .semai).advice == .invalidLiters)
    }
}
