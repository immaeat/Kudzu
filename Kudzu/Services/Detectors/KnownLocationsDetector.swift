/// Finds the folders listed in `KnownLocation`.
struct KnownLocationsDetector: CleanupDetector {
    /// Relative to the home folder.
    static var paths: [String] {
        KnownLocation.all.map(\.path)
    }

    func items(in root: FileNode, home: String) -> [CleanupItem] {
        KnownLocation.all.compactMap { location in
            root.find(path: home + "/" + location.path).map { node in
                CleanupItem(
                    node: node,
                    title: location.title,
                    group: location.group,
                    hint: location.hint,
                    keepsFolder: location.keepsFolder,
                    manualOnly: location.manualOnly,
                    isValuable: location.isValuable
                )
            }
        }
    }
}
