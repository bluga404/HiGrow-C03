import Foundation

/// The tools on the shopping list (D9). Titles and one-line texts come from `GrowPlan`
/// (Persiapan Alat tasks); this adds the photo and the shop search term.
struct ToolInfo: Equatable, Identifiable {
    /// The plan task id, for example "alat.setup.tds". Also the `ToolItem.toolID`.
    let id: String
    /// Asset name, or an SF Symbol name when it contains a ".".
    let imageName: String
    /// What to search for in a shop. Nil for things most people have at home.
    let shopQuery: String?

    var isHomeItem: Bool { shopQuery == nil }
}

enum ToolCatalog {
    static let tools: [ToolInfo] = [
        ToolInfo(id: "alat.setup.benih", imageName: "benih", shopQuery: "benih kangkung"),
        ToolInfo(id: "alat.setup.rockwool", imageName: "rockwool", shopQuery: "rockwool hidroponik"),
        ToolInfo(id: "alat.setup.keranjang", imageName: "keranjangJaring", shopQuery: "net pot hidroponik"),
        ToolInfo(id: "alat.setup.wadah-air", imageName: "wadahAir", shopQuery: "wadah hidroponik kratky"),
        ToolInfo(id: "alat.setup.wadah-kecil", imageName: "wadahKecil", shopQuery: "wadah kecil"),
        ToolInfo(id: "alat.setup.pinset", imageName: "pinset", shopQuery: "pinset"),
        ToolInfo(id: "alat.setup.gergaji", imageName: "gergajiKecil", shopQuery: "gergaji kecil"),
        ToolInfo(id: "alat.setup.air-bersih", imageName: "drop.fill", shopQuery: nil),
        ToolInfo(id: "alat.setup.penggaris", imageName: "penggaris", shopQuery: nil),
        ToolInfo(id: "alat.setup.abmix", imageName: "abmix", shopQuery: "nutrisi AB mix hidroponik"),
        ToolInfo(id: "alat.setup.tds", imageName: "TDSmeter", shopQuery: "TDS meter"),
        ToolInfo(id: "alat.setup.ph", imageName: "pHmeter", shopQuery: "pH meter")
    ]

    static var ids: [String] { tools.map(\.id) }
}

/// Plain shop search links. No affiliate code, no ads, no prices.
enum ShopSearch {
    enum Shop: CaseIterable {
        case tokopedia
        case shopee

        var name: String {
            switch self {
            case .tokopedia: return "Tokopedia"
            case .shopee: return "Shopee"
            }
        }
    }

    static func url(for query: String, in shop: Shop) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        switch shop {
        case .tokopedia:
            components.host = "www.tokopedia.com"
            components.path = "/search"
            components.queryItems = [URLQueryItem(name: "q", value: query)]
        case .shopee:
            components.host = "shopee.co.id"
            components.path = "/search"
            components.queryItems = [URLQueryItem(name: "keyword", value: query)]
        }
        return components.url
    }
}

/// The user's answer for one tool.
enum ToolChoice: Equatable {
    case punya
    case perluBeli
}
