import Foundation

/// Sizes of the larger folders of one scanned location at a certain moment.
struct FolderSnapshot: Codable, Equatable {
    /// Smaller folders are left out to keep the snapshot compact.
    static let minSize: Int64 = 10_000_000

    /// Folder path relative to the location → size. The location itself has an empty path.
    let sizes: [String: Int64]
    /// Number of folders that could not be read.
    let denied: Int

    init(sizes: [String: Int64], denied: Int = 0) {
        self.sizes = sizes
        self.denied = denied
    }

    init(of root: FileNode, denied: Int) {
        var sizes = ["": root.size]
        func add(_ node: FileNode, prefix: String) {
            for child in node.children where child.isDirectory && child.size >= Self.minSize {
                let path = prefix + child.name
                sizes[path] = child.size
                add(child, prefix: path + "/")
            }
        }
        add(root, prefix: "")
        self.init(sizes: sizes, denied: denied)
    }
}
