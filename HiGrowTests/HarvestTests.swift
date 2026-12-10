import Foundation
import SwiftData
import Testing
import UIKit
@testable import HiGrow

@MainActor
struct HarvestTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let noon = Date(timeIntervalSince1970: 1_767_243_600) // 2026-01-01 12:00 WIB

    /// Today is `day` days after Day 0.
    private func makeStore(day: Int) throws -> GrowStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let defaults = UserDefaults(suiteName: "HiGrowTests.\(UUID().uuidString)")!
        let store = GrowStore(context: ModelContext(container), today: noon, calendar: calendar, defaults: defaults)
        try store.startBatch()
        try store.setDayZero(noon.addingTimeInterval(-Double(day) * 86400))
        return store
    }

    private func prompt(day: Int) throws -> HarvestPrompt {
        let store = try makeStore(day: day)
        return HarvestPrompt(engine: try #require(store.engine), status: try #require(store.batch?.status))
    }

    // MARK: When the card shows

    @Test func theHeightCardOpensFromDayTwentyOneNotBefore() throws {
        for day in [0, 7, 14, 20] {
            #expect(try prompt(day: day) == .none, "day \(day)")
        }
        for day in 21...28 {
            #expect(try prompt(day: day) == .askHeight, "day \(day)")
        }
    }

    @Test func theNudgeShowsAfterDayTwentyEightOnly() throws {
        #expect(try prompt(day: 28) == .askHeight)
        #expect(try prompt(day: 29) == .nudge)
        #expect(try prompt(day: 40) == .nudge)
    }

    @Test func nothingShowsOnceHarvested() throws {
        let store = try makeStore(day: 25)
        try store.harvest()
        let engine = try #require(store.engine)
        #expect(HarvestPrompt(engine: engine, status: .harvested) == .none)
    }

    @Test func nudgeWordsSayWaitingMakesStemsTough() {
        #expect(HarvestPrompt.nudgeTitle == "Waktunya panen")
        #expect(HarvestPrompt.nudgeText.contains("keras"))
    }

    // MARK: Saving

    @Test func harvestSavesACardWithoutAPhoto() throws {
        let store = try makeStore(day: 24)
        let card = try #require(try store.harvest())

        #expect(card.daysTaken == 24)
        #expect(card.at == noon)
        #expect(card.photo == nil)
        #expect(store.batch?.status == .harvested)

        let rows = try store.context.fetch(FetchDescriptor<HarvestCard>())
        #expect(rows.count == 1)
        #expect(rows.first?.batch === store.batch)
        #expect(store.harvestCard === rows.first)
    }

    @Test func harvestSavesACardWithAPhoto() throws {
        let store = try makeStore(day: 25)
        let photo = Data([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3])
        try store.harvest(photo: photo)

        let row = try #require(try store.context.fetch(FetchDescriptor<HarvestCard>()).first)
        #expect(row.photo == photo)
        #expect(row.daysTaken == 25)
    }

    @Test func daysTakenIsTheGrowDay() throws {
        for day in [21, 25, 28, 33] {
            let store = try makeStore(day: day)
            #expect(try store.harvest()?.daysTaken == day)
        }
    }

    @Test func harvestWorksOnlyOnceAndOnlyWhileGrowing() throws {
        let store = try makeStore(day: 25)
        #expect(try store.harvest() != nil)
        #expect(try store.harvest() == nil)
        #expect(try store.context.fetch(FetchDescriptor<HarvestCard>()).count == 1)

        let preparing = try makeStore(day: 0)
        preparing.batch?.status = .preparing
        #expect(try preparing.harvest() == nil)
    }

    @Test func aHarvestedBatchStaysCurrentAfterReopening() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: config)
        let context = ModelContext(container)
        let first = GrowStore(context: context, today: noon, calendar: calendar)
        try first.startBatch()
        try first.setDayZero(noon.addingTimeInterval(-25 * 86400))
        try first.harvest()

        let reopened = GrowStore(context: context, today: noon, calendar: calendar)
        #expect(reopened.batch?.status == .harvested)
        #expect(reopened.harvestCard?.daysTaken == 25)
    }

    // MARK: Photo

    @Test func photosAreShrunkToJPEG() throws {
        let size = CGSize(width: 3200, height: 2400)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let big = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.green.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        let png = try #require(big.pngData())

        let prepared = try #require(HarvestPhoto.prepare(png))
        let image = try #require(UIImage(data: prepared))
        #expect(max(image.size.width, image.size.height) <= HarvestPhoto.maxDimension)
        #expect(prepared.count < png.count)
    }

    @Test func notAnImageIsRefused() {
        #expect(HarvestPhoto.prepare(Data([1, 2, 3])) == nil)
    }
}
