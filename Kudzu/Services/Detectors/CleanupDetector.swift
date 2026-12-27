/// Recognizes one kind of removable data. Detectors only read the tree and never delete anything.
protocol CleanupDetector: Sendable {
    /// - Parameters:
    ///   - root: Root of the scanned tree; it does not necessarily contain the home folder.
    ///   - home: Absolute path of the user's home folder.
    func items(in root: FileNode, home: String) -> [CleanupItem]
}
