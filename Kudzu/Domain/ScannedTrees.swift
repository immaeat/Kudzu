/// Everything scanned since launch. The trees may overlap.
struct ScannedTrees {
    private var locations: [String: FileNode] = [:]
    /// The home folder or a part of it, used only to find removable data; nil until it is measured.
    var cleanup: FileNode?

    /// Paths of the scanned locations in alphabetical order.
    var paths: [String] {
        locations.keys.sorted()
    }

    /// Size of each scanned location by its path.
    var sizes: [String: Int64] {
        locations.mapValues(\.size)
    }

    /// All trees without repetition: the cleanup tree may be one of the scanned locations.
    var all: [FileNode] {
        let scanned = paths.compactMap { locations[$0] }
        guard let cleanup, !scanned.contains(cleanup) else { return scanned }
        return [cleanup] + scanned
    }

    /// Tree of a scanned location.
    subscript(path: String) -> FileNode? {
        get { locations[path] }
        set { locations[path] = newValue }
    }

    /// Finds an object by absolute path in any of the scanned locations.
    func find(path: String) -> FileNode? {
        paths.lazy.compactMap { locations[$0]?.find(path: path) }.first
    }
}
