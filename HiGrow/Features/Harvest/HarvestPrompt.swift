import Foundation

/// What the home screen shows about harvest (B4). Worked out from `DayEngine`, no UI.
enum HarvestPrompt: Equatable {
    case none
    /// Day 21 to 28: "Tinggi sudah 20-25 cm?"
    case askHeight
    /// After day 28: "Waktunya panen".
    case nudge

    init(engine: DayEngine, status: GrowStatus) {
        guard status == .growing else {
            self = .none
            return
        }
        if engine.isPastLastDay {
            self = .nudge
        } else if engine.isHarvestWindowOpen {
            self = .askHeight
        } else {
            self = .none
        }
    }

    static let nudgeTitle = String(localized: "Waktunya panen")
    static let nudgeText = String(localized: "Menunggu lebih lama membuat batang kangkung jadi keras.")
}
