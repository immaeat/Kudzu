/// Per-application folders in `~/Library/Caches`.
struct AppCachesDetector: CleanupDetector {
    /// Relative to the home folder.
    static let path = "Library/Caches"

    private static let systemCaches: Set<String> = ["CloudKit", "FamilyCircle", "GeoServices", "PassKit"]

    func items(in root: FileNode, home: String) -> [CleanupItem] {
        let caches = root.find(path: home + "/" + Self.path)?.children ?? []
        return caches
            .filter { !Self.isSystemCache($0.name) }
            .map { CleanupItem(node: $0, title: $0.name, group: .caches) }
    }

    /// Caches owned by macOS are left alone.
    private static func isSystemCache(_ name: String) -> Bool {
        name.hasPrefix("com.apple.") || systemCaches.contains(name)
    }
}
