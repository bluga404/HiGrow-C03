import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct ProblemRulesTests {
    // MARK: Every sign gives a card

    @Test func everySignGivesACardWithOneToThreeSteps() {
        #expect(ProblemSign.allCases.count == 6)
        for sign in ProblemSign.allCases {
            for day in [nil, 3, 10, 18, 25] as [Int?] {
                for ppm in [nil, 100, 500, 900, 2000] as [Int?] {
                    let advice = ProblemRules(sign: sign, day: day, lastPPM: ppm).advice
                    #expect(advice.sign == sign)
                    #expect((1...3).contains(advice.steps.count), "\(sign) day \(String(describing: day)) ppm \(String(describing: ppm))")
                    #expect(!advice.cause.title.isEmpty)
                    #expect(advice.steps.allSatisfy { !$0.isEmpty })
                }
            }
        }
    }

    @Test func signTitlesAreTheSixFromTheSpec() {
        #expect(ProblemSign.allCases.map(\.title) == [
            "Tidak tumbuh", "Daun kuning", "Layu", "Akar coklat", "Kurus dan tinggi", "Lumut"
        ])
    }

    @Test func eachSignHasItsOwnFirstCause() {
        // Day 10 is Fase Tumbuh, target 500. A reading at target keeps PPM out of the way.
        func first(_ sign: ProblemSign) -> String {
            ProblemRules(sign: sign, day: 10, lastPPM: 500).advice.cause.id
        }
        #expect(first(.tidakTumbuh) == "benihBaru")
        #expect(first(.daunKuning) == "kurangSinar")
        #expect(first(.layu) == "airKurang")
        #expect(first(.akarCoklat) == "akarTerendam")
        #expect(first(.kurusTinggi) == "kurangSinar")
        #expect(first(.lumut) == "cahayaMasuk")
    }

    @Test func tidakTumbuhIsTheSameTwoStepsAsTheOldSproutScreen() {
        let advice = ProblemRules(sign: .tidakTumbuh, day: nil, lastPPM: nil).advice
        #expect(advice.steps == ["Pakai benih baru.", "Pindahkan ke tempat yang lebih hangat."])
        #expect(advice.tool == nil)
    }

    @Test func wordingSaysKemungkinan() {
        for sign in ProblemSign.allCases {
            #expect(ProblemRules(sign: sign, day: 10, lastPPM: 500).advice.cause.title.contains("kemungkinan"))
        }
    }

    // MARK: No PPM reading

    @Test func withoutAPPMReadingStepOneIsCekPPMDulu() {
        let advice = ProblemRules(sign: .daunKuning, day: 10, lastPPM: nil).advice
        #expect(advice.cause.id == "nutrisiKurang")
        #expect(advice.steps.first == "Cek PPM dulu.")
        #expect(advice.steps.count == 3)
        #expect(advice.tool == .ppmHelper)
    }

    @Test func cekPPMDuluOnlyWhereNutrientsAreUsed() {
        // Fase Semai (day 3) and before Day 0 use no nutrient.
        for day in [nil, 3] as [Int?] {
            for sign in ProblemSign.allCases {
                let steps = ProblemRules(sign: sign, day: day, lastPPM: nil).advice.steps
                #expect(!steps.contains("Cek PPM dulu."))
            }
        }
        // A cause that is not about nutrients keeps its own step 1.
        #expect(ProblemRules(sign: .akarCoklat, day: 10, lastPPM: nil).advice.steps.first == "Turunkan air supaya ada jarak udara di bawah keranjang.")
    }

    // MARK: Low and high PPM

    @Test func lowPPMPutsNutrientShortageFirstAndShowsTheReading() {
        let advice = ProblemRules(sign: .daunKuning, day: 10, lastPPM: 300).advice
        #expect(advice.cause.id == "nutrisiKurang")
        #expect(advice.steps.first == "PPM terakhir 300, target 500.")
        #expect(advice.tool == .ppmHelper)
        #expect(!advice.steps.contains("Cek PPM dulu."))
    }

    @Test func highPPMPutsTooStrongFirst() {
        let daun = ProblemRules(sign: .daunKuning, day: 10, lastPPM: 900).advice
        #expect(daun.cause.id == "nutrisiPekat")
        #expect(daun.steps.first == "PPM terakhir 900, target 500.")

        let layu = ProblemRules(sign: .layu, day: 17, lastPPM: 1100).advice   // Rimbun, target 800
        #expect(layu.cause.id == "nutrisiPekat")
    }

    @Test func theTargetFollowsThePhase() {
        #expect(ProblemRules(sign: .layu, day: 10, lastPPM: 1).targetPPM == 500)
        #expect(ProblemRules(sign: .layu, day: 17, lastPPM: 1).targetPPM == 800)
        #expect(ProblemRules(sign: .layu, day: 25, lastPPM: 1).targetPPM == 1200)
        #expect(ProblemRules(sign: .layu, day: 3, lastPPM: 1).targetPPM == nil)
        #expect(ProblemRules(sign: .layu, day: nil, lastPPM: 1).targetPPM == nil)
    }

    @Test func aReadingNearTheTargetCountsAsFine() {
        let advice = ProblemRules(sign: .daunKuning, day: 10, lastPPM: 540).advice
        #expect(advice.cause.id == "kurangSinar")
    }

    // MARK: Second cause

    @Test func theSameSignOnTheNextDayShowsTheSecondCause() {
        let first = ProblemRules(sign: .daunKuning, day: 10, lastPPM: 500, earlierDays: 0).advice
        let second = ProblemRules(sign: .daunKuning, day: 11, lastPPM: 500, earlierDays: 1).advice
        #expect(first.cause.id == "kurangSinar")
        #expect(first.nextCause?.id == "nutrisiKurang")
        #expect(second.cause.id == "nutrisiKurang")
        #expect(second.cause.id == first.nextCause?.id)
    }

    @Test func theLastCauseRepeatsWhenTheListRunsOut() {
        let late = ProblemRules(sign: .lumut, day: 10, lastPPM: 500, earlierDays: 9).advice
        #expect(late.cause.id == "airLama")
        #expect(late.nextCause == nil)
    }

    // MARK: Store: saving, history and the alert

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let noon = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB

    private final class FakeProblemAlerts: ProblemAlertScheduling {
        var booked: [(Date, ProblemSign)] = []
        func book(at fireDate: Date, sign: ProblemSign) { booked.append((fireDate, sign)) }
        func cancel() {}
    }

    private func makeStore(alerts: FakeProblemAlerts, dayZeroDaysAgo: Int = 10) throws -> GrowStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let defaults = UserDefaults(suiteName: "HiGrowTests.\(UUID().uuidString)")!
        let store = GrowStore(context: ModelContext(container), today: noon, calendar: calendar, defaults: defaults, problemAlerts: alerts)
        try store.startBatch()
        try store.setDayZero(noon.addingTimeInterval(-Double(dayZeroDaysAgo) * 86400))
        return store
    }

    @Test func pickingASignSavesItAndBooksTomorrowAtTheAlertHour() throws {
        let alerts = FakeProblemAlerts()
        let store = try makeStore(alerts: alerts)

        let advice = try store.reportProblem(.daunKuning)

        #expect(advice.sign == .daunKuning)
        #expect(try store.context.fetch(FetchDescriptor<ProblemCheck>()).count == 1)
        #expect(alerts.booked.count == 1)
        #expect(alerts.booked.first?.1 == .daunKuning)

        let fire = try #require(alerts.booked.first?.0)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        #expect(parts.day == 2 && parts.month == 1 && parts.year == 2026)
        #expect(parts.hour == 7 && parts.minute == 0)
    }

    @Test func theAlertFollowsTheAlertHourSetting() throws {
        let alerts = FakeProblemAlerts()
        let store = try makeStore(alerts: alerts)
        store.setAlertHour(18)
        try store.reportProblem(.layu)
        let fire = try #require(alerts.booked.first?.0)
        #expect(calendar.component(.hour, from: fire) == 18)
    }

    @Test func everySignBooksAnAlertThroughTheStore() throws {
        let alerts = FakeProblemAlerts()
        let store = try makeStore(alerts: alerts)
        for sign in ProblemSign.allCases {
            try store.reportProblem(sign)
        }
        #expect(alerts.booked.map(\.1) == ProblemSign.allCases)
    }

    @Test func theSameSignTheNextDayGivesTheSecondCause() throws {
        let alerts = FakeProblemAlerts()
        let store = try makeStore(alerts: alerts)
        let first = try store.reportProblem(.daunKuning)

        // Same day again: still the first cause.
        #expect(store.problemAdvice(for: .daunKuning).cause.id == first.cause.id)

        store.today = noon.addingTimeInterval(86400)
        let second = try store.reportProblem(.daunKuning)
        #expect(second.cause.id != first.cause.id)
        #expect(second.cause.id == first.nextCause?.id)
    }

    @Test func theLastPPMReadingFeedsTheCard() throws {
        let store = try makeStore(alerts: FakeProblemAlerts())
        #expect(store.problemAdvice(for: .daunKuning).steps.first == "Cek PPM dulu.")

        try store.recordPPM(reading: 250, liters: 1)
        let advice = store.problemAdvice(for: .daunKuning)
        #expect(advice.cause.id == "nutrisiKurang")
        #expect(advice.steps.first == "PPM terakhir 250, target 500.")
    }

    @Test func recheckAlertTapOpensThePicker() {
        let info: [AnyHashable: Any] = [SproutAlert.routeKey: ProblemAlert.routeValue]
        #expect(ProblemAlert.opensProblemPicker(info))
        #expect(!SproutAlert.opensSproutCheck(info))
        #expect(!ProblemAlert.opensProblemPicker([SproutAlert.routeKey: SproutAlert.routeValue]))
        #expect(ProblemAlert.body(for: .lumut) == "Cek lagi: Lumut. Apakah sudah membaik?")
    }
}
