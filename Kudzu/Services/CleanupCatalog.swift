import Foundation

/// Finds things worth cleaning in a scanned tree by running a list of detectors.
enum CleanupCatalog {
    /// To support a new kind of data, add a `KnownLocation` if it lives at a fixed path,
    /// or implement `CleanupDetector` and register it here.
    ///
    /// Order matters: if two detectors report the same folder, the first one wins.
    private static let detectors: [any CleanupDetector] = [
        KnownLocationsDetector(),
        AppCachesDetector(),
        DotCacheDetector(),
        ProjectDependenciesDetector(),
    ]

    /// Non-empty items from all trees, largest first. A folder present in several trees is reported once.
    ///
    /// - Parameter home: The home folder as the system reports it; each tree may spell it differently.
    static func items(in trees: [FileNode], home: String) -> [CleanupItem] {
        var seen = Set<String>()
        return trees
            .flatMap { tree in
                let home = DataVolume.home(home, inTreeAt: tree.path)
                return detectors.flatMap { $0.items(in: tree, home: home) }
            }
            .filter { $0.node.size > 0 && seen.insert(DataVolume.canonical($0.id)).inserted }
            .sorted { $0.node.size > $1.node.size }
    }
}
