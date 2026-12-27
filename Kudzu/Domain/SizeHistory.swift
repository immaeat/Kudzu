import Foundation

struct SizeSnapshot: Codable, Equatable {
    let date: Date
    let size: Int64
}

/// How much a folder grew (or shrank, if negative) since a certain moment.
struct SizeChange: Equatable {
    let bytes: Int64
    let since: Date
}

/// Sizes of one folder over time, oldest first.
struct SizeHistory: Codable, Equatable {
    private static let limit = 400
    private static let comparisonPeriod: TimeInterval = 7 * 24 * 60 * 60

    private(set) var snapshots: [SizeSnapshot] = []

    var latest: SizeSnapshot? {
        snapshots.last
    }

    /// Adds a measurement. Past days are thinned out to their last measurement.
    mutating func record(_ size: Int64, at date: Date = .now, calendar: Calendar = .current) {
        var kept: [SizeSnapshot] = []
        for snapshot in snapshots {
            if let last = kept.last, calendar.isDate(last.date, inSameDayAs: snapshot.date),
               !calendar.isDate(snapshot.date, inSameDayAs: date) {
                kept.removeLast()
            }
            kept.append(snapshot)
        }
        kept.append(SizeSnapshot(date: date, size: size))
        snapshots = Array(kept.suffix(Self.limit))
    }

    /// Compares the latest size with the one a week earlier, or with the oldest known if the history is shorter.
    var change: SizeChange? {
        guard let latest else { return nil }
        let earlier = snapshots.dropLast()
        let weekAgo = latest.date.addingTimeInterval(-Self.comparisonPeriod)
        guard let base = earlier.last(where: { $0.date <= weekAgo }) ?? earlier.first else { return nil }
        return SizeChange(bytes: latest.size - base.size, since: base.date)
    }
}
