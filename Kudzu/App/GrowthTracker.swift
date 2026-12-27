import Foundation

/// Saves a snapshot of every scan and compares the location on screen with an earlier one.
struct GrowthTracker {
    private struct Measurement {
        let date: Date
        /// Number of folders that could not be read.
        let denied: Int
    }

    private let snapshots: SnapshotStore
    /// When each location was last saved as a snapshot.
    private var measurements: [String: Measurement] = [:]

    /// Earlier snapshots the current location can be compared with, oldest first.
    private(set) var baselines: [Date] = []
    /// What has grown in the current location; nil if there is nothing to compare with.
    private(set) var growth: FolderGrowth?

    init(snapshots: SnapshotStore) {
        self.snapshots = snapshots
    }

    mutating func record(_ tree: FileNode, at path: String, denied: Int) {
        // Without a saved snapshot the next comparison simply uses an older one.
        let date = try? snapshots.record(FolderSnapshot(of: tree, denied: denied), for: path)
        measurements[path] = Measurement(date: date ?? .now, denied: denied)
    }

    /// Saves the sizes left after a cleanup; otherwise the next scan would be compared with those from before it.
    ///
    /// Trees opened from cleanup items were never scanned as locations and have no snapshots.
    mutating func recordAgain(_ tree: FileNode, at path: String) {
        guard let denied = measurements[path]?.denied else { return }
        record(tree, at: path, denied: denied)
    }

    /// Compares a location with the snapshot taken at `date`, or with the default one if nil.
    ///
    /// - Parameter root: Tree of the location; nil if it has not been scanned.
    mutating func compare(_ root: FileNode?, at path: String, since date: Date? = nil) {
        growth = nil
        baselines = []
        guard let root else { return }
        let measurement = measurements[path] ?? Measurement(date: .now, denied: 0)
        baselines = snapshots.dates(for: path).filter { $0 < measurement.date }
        guard let baseline = date ?? SnapshotStore.defaultBaseline(among: baselines, for: measurement.date),
              let snapshot = snapshots.snapshot(for: path, at: baseline) else { return }
        growth = FolderGrowth(of: root, denied: measurement.denied, since: baseline, snapshot: snapshot)
    }
}
