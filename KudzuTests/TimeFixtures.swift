import Foundation

extension TimeInterval {
    static let day: TimeInterval = 24 * 60 * 60
}

extension Calendar {
    /// Keeps tests independent of the time zone they run in.
    static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()
}
