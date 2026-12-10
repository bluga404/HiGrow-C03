import Foundation
import SwiftData
import Testing
@testable import HiGrow

@MainActor
struct ShoppingListTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!
        return calendar
    }()
    private let noon = Date(timeIntervalSince1970: 1_767_243_600)

    private func makeStore(context: ModelContext? = nil) throws -> GrowStore {
        let context = try context ?? ModelContext(
            ModelContainer(for: Schema(HiGrowSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        )
        return GrowStore(context: context, today: noon, calendar: calendar)
    }

    @Test func catalogMatchesThePlanToolsInOrder() {
        let planIDs = GrowPlan.kangkung.phases.first { $0.id == "persiapanAlat" }!.tasks.map(\.id)
        #expect(ToolCatalog.ids == planIDs)
        #expect(ToolCatalog.tools.count == 12)
        #expect(Set(ToolCatalog.ids).count == 12)
    }

    @Test func onlyHomeItemsHaveNoShopButton() {
        let home = ToolCatalog.tools.filter(\.isHomeItem).map(\.id)
        #expect(home == ["alat.setup.air-bersih", "alat.setup.penggaris"])
        #expect(ToolCatalog.tools.filter { !$0.isHomeItem }.allSatisfy { !($0.shopQuery ?? "").isEmpty })
    }

    @Test func shopLinksArePlainSearches() {
        #expect(ShopSearch.url(for: "TDS meter", in: .tokopedia)?.absoluteString == "https://www.tokopedia.com/search?q=TDS%20meter")
        #expect(ShopSearch.url(for: "TDS meter", in: .shopee)?.absoluteString == "https://shopee.co.id/search?keyword=TDS%20meter")
        for tool in ToolCatalog.tools {
            guard let query = tool.shopQuery else { continue }
            for shop in ShopSearch.Shop.allCases {
                let url = ShopSearch.url(for: query, in: shop)
                #expect(url?.scheme == "https")
                #expect(url?.query?.isEmpty == false)
            }
        }
    }

    @Test func choicesAreSavedAsToolItems() throws {
        let store = try makeStore()
        #expect(store.toolChoice("alat.setup.tds") == nil)

        try store.setTool("alat.setup.tds", owned: false)
        #expect(store.toolChoice("alat.setup.tds") == .perluBeli)

        try store.setTool("alat.setup.tds", owned: true)
        #expect(store.toolChoice("alat.setup.tds") == .punya)

        let rows = try store.context.fetch(FetchDescriptor<ToolItem>())
        #expect(rows.count == 1)
        #expect(rows.first?.toolID == "alat.setup.tds")
        #expect(rows.first?.owned == true)
    }

    @Test func phaseEndsOnlyWhenEveryToolIsPunya() throws {
        let store = try makeStore()
        #expect(!store.ownsAllTools(ToolCatalog.ids))

        for id in ToolCatalog.ids.dropLast() {
            try store.setTool(id, owned: true)
        }
        #expect(!store.ownsAllTools(ToolCatalog.ids))

        try store.setTool(ToolCatalog.ids.last!, owned: false)
        #expect(!store.ownsAllTools(ToolCatalog.ids))

        try store.setTool(ToolCatalog.ids.last!, owned: true)
        #expect(store.ownsAllTools(ToolCatalog.ids))
    }

    @Test func choicesSurviveReopeningTheStore() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("tools.store")

        do {
            let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: ModelConfiguration(url: url))
            let store = try makeStore(context: ModelContext(container))
            try store.setTool("alat.setup.pinset", owned: true)
            try store.setTool("alat.setup.tds", owned: false)
        }

        let container = try ModelContainer(for: Schema(HiGrowSchema.models), configurations: ModelConfiguration(url: url))
        let reopened = try makeStore(context: ModelContext(container))
        #expect(reopened.toolChoice("alat.setup.pinset") == .punya)
        #expect(reopened.toolChoice("alat.setup.tds") == .perluBeli)
        #expect(reopened.toolChoice("alat.setup.abmix") == nil)
    }

    @Test func toolRowsStayWhenANewBatchStarts() throws {
        let store = try makeStore()
        for id in ToolCatalog.ids {
            try store.setTool(id, owned: true)
        }
        let first = try store.startBatch()
        first.status = .harvested
        try store.startBatch()   // "Tanam baru"
        #expect(store.ownsAllTools(ToolCatalog.ids))
        #expect(try store.context.fetch(FetchDescriptor<ToolItem>()).count == 12)
    }

    @Test func oldTwelveBoxTitlesAreAllInTheCatalog() {
        let oldTitles = ChecklistData.persiapanAlat.compactMap(\.title)
        let planTitles = GrowPlan.kangkung.tasks.filter { ToolCatalog.ids.contains($0.id) }.compactMap(\.title)
        #expect(oldTitles == planTitles)
    }
}
