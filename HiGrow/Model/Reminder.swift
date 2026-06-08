import Foundation

struct Reminder {
    let title: String
    var isTimeOn: Bool = true
    var time: Date = Date()
    var repeatOption: String = "Daily"

    var displayTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH.mm"
        let timeString = formatter.string(from: time)
        return "\(repeatOption) • \(timeString) WIB"
    }
}
