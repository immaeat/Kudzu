import Foundation

/// A folder that takes more space than it did in an earlier snapshot.
struct GrownFolder: Identifiable {
    let node: FileNode
    /// Nil if the snapshot does not have the folder: it did not exist or was below `FolderSnapshot.minSize`.
    let oldSize: Int64?

    var id: FileNode.ID {
        node.id
    }

    var growth: Int64 {
        node.size - (oldSize ?? 0)
    }
}

/// What has grown in a location since an earlier snapshot.
struct FolderGrowth {
    /// Smaller growth is noise.
    static let minGrowth: Int64 = 20_000_000

    let since: Date
    /// Change of the whole location; may be negative even though some folders have grown.
    let total: Int64
    /// Largest growth first. No folder is inside another one, so nothing is counted twice.
    let folders: [GrownFolder]
    /// The snapshot missed folders that can be read now, so some of the growth may not be real.
    let hadLessAccess: Bool

    init(of root: FileNode, denied: Int, since date: Date, snapshot: FolderSnapshot) {
        since = date
        total = root.size - (snapshot.sizes[""] ?? 0)
        folders = Self.grown(root, path: "", in: snapshot).sorted { $0.growth > $1.growth }
        hadLessAccess = snapshot.denied > denied
    }

    /// Finds the deepest folders that explain the growth.
    private static func grown(_ node: FileNode, path: String, in snapshot: FolderSnapshot) -> [GrownFolder] {
        let folder = GrownFolder(node: node, oldSize: snapshot.sizes[path])
        // Everything inside a new folder is new as well, so the folder itself says enough.
        guard folder.oldSize != nil else { return folder.growth >= minGrowth ? [folder] : [] }

        // Look inside even if this folder has not grown: something else in it may have been deleted.
        let prefix = path.isEmpty ? "" : path + "/"
        let inside = node.children.filter(\.isDirectory).flatMap { grown($0, path: prefix + $0.name, in: snapshot) }
        let explained = inside.reduce(Int64(0)) { $0 + $1.growth }
        // Growth spread over files and many small folders is only visible at this level.
        return folder.growth >= minGrowth && explained < folder.growth / 2 ? [folder] : inside
    }
}
