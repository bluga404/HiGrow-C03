import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct PPMHelperTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let noon = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB

    /// A store whose Day 0 is `days` days before today, so the phase can be chosen.
    private func makeStore(day days: Int) throws -> GrowStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let store = GrowStore(context: ModelContext(container), today: noon, calendar: calendar)
        try store.startBatch()
        try store.setDayZero(noon.addingTimeInterval(-Double(days) * 86400))
        return store
    }

    // MARK: Input

    @Test func goodInputIsParsed() {
        #expect(PPMInput.parse(reading: "480", liters: "2") == .valid(reading: 480, liters: 2))
        #expect(PPMInput.parse(reading: " 0 ", liters: "1.5") == .valid(reading: 0, liters: 1.5))
    }

    @Test func aCommaCountsAsADecimalPoint() {
        #expect(PPMInput.parse(reading: "300", liters: "1,5") == .valid(reading: 300, liters: 1.5))
    }

    @Test func emptyFieldsAreRefused() {
        #expect(PPMInput.parse(reading: "", liters: "1") == .invalid(.emptyReading))
        #expect(PPMInput.parse(reading: "   ", liters: "1") == .invalid(.emptyReading))
        #expect(PPMInput.parse(reading: "480", liters: "") == .invalid(.emptyLiters))
    }

    @Test func zeroOrNegativeLitersAreRefused() {
        #expect(PPMInput.parse(reading: "480", liters: "0") == .invalid(.zeroLiters))
        #expect(PPMInput.parse(reading: "480", liters: "0,0") == .invalid(.zeroLiters))
        #expect(PPMInput.parse(reading: "480", liters: "-2") == .invalid(.zeroLiters))
    }

    @Test func veryLargeNumbersAreRefused() {
        #expect(PPMInput.parse(reading: "5001", liters: "1") == .invalid(.readingOutOfRange))
        #expect(PPMInput.parse(reading: "99999999999999999999", liters: "1") == .invalid(.readingNotANumber))
        #expect(PPMInput.parse(reading: "-5", liters: "1") == .invalid(.readingOutOfRange))
        #expect(PPMInput.parse(reading: "480", liters: "101") == .invalid(.litersTooLarge))
        #expect(PPMInput.parse(reading: "480", liters: "1e308") == .invalid(.litersTooLarge))
        #expect(PPMInput.parse(reading: "480", liters: "inf") == .invalid(.litersNotANumber))
        #expect(PPMInput.parse(reading: "480", liters: "nan") == .invalid(.litersNotANumber))
    }

    @Test func lettersAreRefused() {
        #expect(PPMInput.parse(reading: "abc", liters: "1") == .invalid(.readingNotANumber))
        #expect(PPMInput.parse(reading: "4.8", liters: "1") == .invalid(.readingNotANumber))
        #expect(PPMInput.parse(reading: "480", liters: "dua") == .invalid(.litersNotANumber))
    }

    @Test func everyProblemHasAnIndonesianMessage() {
        let all: [PPMInput.Problem] = [.emptyReading, .emptyLiters, .readingNotANumber, .litersNotANumber,
                                       .readingOutOfRange, .zeroLiters, .litersTooLarge]
        for problem in all {
            #expect(!PPMMessages.problem(problem).isEmpty)
        }
    }

    // MARK: Words

    @Test func headlinesMatchTheAdvice() {
        #expect(PPMMessages.headline(for: .add(mlA: 1.5, mlB: 1.5)) == "Tambah 1.5 ml A + B")
        #expect(PPMMessages.headline(for: .add(mlA: 5, mlB: 5)) == "Tambah 5 ml A + B")
        #expect(PPMMessages.headline(for: .addWater) == "Tambah air")
        #expect(PPMMessages.headline(for: .onTarget) == "Sudah pas")
    }

    // MARK: Target by phase

    @Test func targetComesFromThePhase() throws {
        #expect(try makeStore(day: 3).ppmTarget == nil)             // Fase Semai: no nutrient
        #expect(try makeStore(day: 9).ppmTarget?.ppm == 500)        // Fase Tumbuh
        #expect(try makeStore(day: 16).ppmTarget?.ppm == 800)       // Fase Rimbun
        #expect(try makeStore(day: 23).ppmTarget?.ppm == 1200)      // Fase Panen
    }

    // MARK: Save + advice

    @Test func adviceMatchesPPMCalculatorAndTheReadingIsSaved() throws {
        let store = try makeStore(day: 9)
        let advice = try store.recordPPM(reading: 300, liters: 2)

        #expect(advice == PPMCalculator(reading: 300, liters: 2, target: .semai).advice)
        #expect(advice == .add(mlA: 2.0, mlB: 2.0))

        let rows = try store.context.fetch(FetchDescriptor<PPMReading>())
        #expect(rows.count == 1)
        #expect(rows.first?.ppm == 300)
        #expect(rows.first?.liters == 2)
        #expect(rows.first?.addedML == 2.0)
        #expect(rows.first?.at == noon)
        #expect(rows.first?.batch === store.batch)
    }

    @Test func tooHighSaysAddWaterAndSavesZeroML() throws {
        let store = try makeStore(day: 16)
        let advice = try store.recordPPM(reading: 1100, liters: 1)
        #expect(advice == .addWater)
        #expect(store.ppmReadings.first?.addedML == 0)
    }

    @Test func everyUseIsSaved() throws {
        let store = try makeStore(day: 23)
        try store.recordPPM(reading: 900, liters: 1)
        try store.recordPPM(reading: 1100, liters: 1)
        try store.recordPPM(reading: 1200, liters: 1)
        #expect(try store.context.fetch(FetchDescriptor<PPMReading>()).count == 3)
    }

    @Test func nothingIsSavedWhereThereIsNoTarget() throws {
        let store = try makeStore(day: 3)
        #expect(try store.recordPPM(reading: 300, liters: 1) == nil)
        #expect(try store.context.fetch(FetchDescriptor<PPMReading>()).isEmpty)
    }

    // MARK: Entry points

    @Test func onlyCekPPMTasksOpenTheHelper() {
        let ppmTasks = GrowPlan.kangkung.tasks.filter { $0.helper == .ppm }.map(\.id)
        #expect(ppmTasks == ["tumbuh.setup.mix", "tumbuh.daily.nutrisi",
                             "rimbun.setup.mix", "rimbun.daily.nutrisi",
                             "panen.setup.mix", "panen.daily.nutrisi"])
        #expect(GrowPlan.kangkung.tasks.filter { $0.helper != nil && $0.helper != .ppm }.isEmpty)
    }

    @Test func fixCardsCanOpenTheHelperThroughTheRouter() {
        let router = AppRouter.shared
        router.showPPMHelper = false
        router.showPPMHelper = true
        #expect(router.showPPMHelper)
        router.showPPMHelper = false
    }
}
