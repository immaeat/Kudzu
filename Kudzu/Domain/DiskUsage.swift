import Foundation

/// Capacity snapshot of the volume that contains a given path.
struct DiskUsage {
    var total: Int64 = 0
    var free: Int64 = 0
    /// Space macOS can reclaim on its own (local snapshots, evictable iCloud files).
    var purgeable: Int64 = 0

    var used: Int64 {
        max(0, total - free)
    }

    /// Returns an empty value when the volume cannot be queried.
    static func read(for path: String) -> DiskUsage {
        let keys: Set<URLResourceKey> = [
            .volumeTotalCapacityKey, .volumeAvailableCapacityKey, .volumeAvailableCapacityForImportantUsageKey,
        ]
        guard let values = try? URL(fileURLWithPath: path).resourceValues(forKeys: keys) else { return DiskUsage() }
        let free = Int64(values.volumeAvailableCapacity ?? 0)
        // "Important usage" capacity counts purgeable space as available; the difference is what can be purged.
        let important = values.volumeAvailableCapacityForImportantUsage ?? free
        return DiskUsage(total: Int64(values.volumeTotalCapacity ?? 0), free: free, purgeable: max(0, important - free))
    }
}
