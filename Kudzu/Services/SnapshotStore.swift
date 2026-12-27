import CryptoKit
import Foundation

/// Keeps folder snapshots on disk: a directory per location with a file per snapshot, named by its time.
struct SnapshotStore {
    private static let limit = 30
    private static let comparisonPeriod: TimeInterval = 7 * 24 * 60 * 60

    let directory: URL

    static var standard: SnapshotStore {
        SnapshotStore(directory: .applicationSupportDirectory.appending(path: "Kudzu/Snapshots"))
    }

    /// Saves a snapshot and removes the ones no longer needed. Returns the date the snapshot is stored under.
    @discardableResult
    func record(
        _ snapshot: FolderSnapshot,
        for location: String,
        at date: Date = .now,
        calendar: Calendar = .current
    ) throws -> Date {
        try FileManager.default.createDirectory(at: folder(for: location), withIntermediateDirectories: true)
        // File names hold milliseconds, so drop anything finer to be able to compare dates.
        let stored = Self.date(milliseconds: Self.milliseconds(date))
        try JSONEncoder().encode(snapshot).write(to: file(for: location, at: stored), options: .atomic)
        let all = dates(for: location)
        for extra in Set(all).subtracting(Self.kept(all, now: stored, calendar: calendar)) {
            try? FileManager.default.removeItem(at: file(for: location, at: extra))
        }
        return stored
    }

    /// Dates of the stored snapshots, oldest first.
    func dates(for location: String) -> [Date] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder(for: location).path)) ?? []
        return names.filter { $0.hasSuffix(".json") }
            .compactMap { Int64($0.dropLast(5)) }
            .sorted()
            .map(Self.date(milliseconds:))
    }

    func snapshot(for location: String, at date: Date) -> FolderSnapshot? {
        guard let data = try? Data(contentsOf: file(for: location, at: date)) else { return nil }
        return try? JSONDecoder().decode(FolderSnapshot.self, from: data)
    }

    /// The date to compare with by default: a week before `date`, or the oldest one if the history is shorter.
    static func defaultBaseline(among dates: [Date], for date: Date) -> Date? {
        dates.last { $0 <= date.addingTimeInterval(-comparisonPeriod) } ?? dates.first
    }

    /// Past days keep their last snapshot; today also keeps the first one, to show what has changed during the day.
    static func kept(_ dates: [Date], now: Date, calendar: Calendar) -> [Date] {
        let days = Dictionary(grouping: dates) { calendar.startOfDay(for: $0) }
        let today = calendar.startOfDay(for: now)
        let kept = days.flatMap { day, dates in
            Set([dates.max(), day == today ? dates.min() : nil].compactMap(\.self))
        }
        return Array(kept.sorted().suffix(limit))
    }

    /// Paths may be longer than a file name can be, so use a hash.
    private func folder(for location: String) -> URL {
        let hash = SHA256.hash(data: Data(location.utf8)).map { String(format: "%02x", $0) }.joined()
        return directory.appending(path: hash)
    }

    private func file(for location: String, at date: Date) -> URL {
        folder(for: location).appending(path: "\(Self.milliseconds(date)).json")
    }

    private static func milliseconds(_ date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }

    private static func date(milliseconds: Int64) -> Date {
        Date(timeIntervalSince1970: Double(milliseconds) / 1000)
    }
}
