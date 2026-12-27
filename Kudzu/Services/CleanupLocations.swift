import Foundation

/// The fixed places worth checking for removable data. They are measured on their own,
/// so cleanup works no matter which folders the user scans.
enum CleanupLocations {
    /// Paths relative to the home folder; none of them is inside another.
    static var paths: [String] {
        let all = KnownLocationsDetector.paths + [AppCachesDetector.path, DotCacheDetector.path]
        return all.filter { path in !all.contains { path.hasPrefix($0 + "/") } }
    }

    /// Builds a partial tree of the home folder out of separately scanned locations.
    ///
    /// The sizes of the home folder and of the folders leading to the locations are incomplete, so never show them.
    static func tree(home: String, scanned: [FileNode]) -> FileNode {
        let root = FileNode(name: home, isDirectory: true)
        // Same threshold as inside a scanned tree.
        for location in scanned where location.size >= DiskScanner.minDirectorySize {
            guard location.name.hasPrefix(home + "/") else { continue }
            var parent = root
            let parts = location.name.dropFirst(home.count + 1).split(separator: "/").map(String.init)
            for part in parts {
                if let next = parent.child(named: part) {
                    parent = next
                } else {
                    let next = FileNode(name: part, isDirectory: true)
                    parent.add(next)
                    parent = next
                }
            }
            parent.replace(with: location.copy())
        }
        return root
    }
}
