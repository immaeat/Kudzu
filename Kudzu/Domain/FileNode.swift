import Foundation

/// Node of the scanned tree: a folder or a large file. Small objects get no node of their own,
/// but their size is included in the parent's `size`.
///
/// `@unchecked Sendable`: the scanner builds the tree in the background and hands it over when done;
/// after that it is only mutated on the main thread.
final class FileNode: Identifiable, Hashable, @unchecked Sendable {
    /// File name; for the root, the full path.
    let name: String
    let isDirectory: Bool
    var size: Int64
    var children: [FileNode] = []
    private(set) weak var parent: FileNode?

    init(name: String, isDirectory: Bool, size: Int64 = 0) {
        self.name = name
        self.isDirectory = isDirectory
        self.size = size
    }

    /// Absolute path, computed from the ancestors. Only valid while the node is attached to its tree.
    var path: String {
        guard let parent else { return name }
        let base = parent.path
        return base == "/" ? "/" + name : base + "/" + name
    }

    var url: URL {
        URL(fileURLWithPath: path, isDirectory: isDirectory)
    }

    var displayName: String {
        parent == nil ? name.lastPathComponent : name
    }

    /// Total size of the objects too small to have their own node.
    var remainder: Int64 {
        max(0, size - children.reduce(0) { $0 + $1.size })
    }

    /// Chain from the root to this node, inclusive.
    var ancestors: [FileNode] {
        var result: [FileNode] = [self]
        while let next = result.last?.parent {
            result.append(next)
        }
        return result.reversed()
    }

    func add(_ child: FileNode) {
        child.parent = self
        children.append(child)
    }

    /// Independent copy of the subtree. As a root of its own, it is named by its full path.
    func copy() -> FileNode {
        copy(named: path)
    }

    private func copy(named name: String) -> FileNode {
        let result = FileNode(name: name, isDirectory: isDirectory, size: size)
        for child in children {
            result.add(child.copy(named: child.name))
        }
        return result
    }

    func sortChildren() {
        children.sort { $0.size > $1.size }
    }

    func child(named name: String) -> FileNode? {
        children.first { $0.name == name }
    }

    /// Finds a node by absolute path. Must be called on the root.
    func find(path target: String) -> FileNode? {
        if target == name {
            return self
        }
        let prefix = name == "/" ? "/" : name + "/"
        guard target.hasPrefix(prefix) else { return nil }
        var node = self
        for part in target.dropFirst(prefix.count).split(separator: "/") {
            guard let next = node.child(named: String(part)) else { return nil }
            node = next
        }
        return node
    }

    /// Depth-first traversal. Return false from `body` to skip the node's children.
    func visit(_ body: (FileNode) -> Bool) {
        guard body(self) else { return }
        for child in children {
            child.visit(body)
        }
    }

    /// All files that have a node, largest first.
    func files() -> [FileNode] {
        var result: [FileNode] = []
        visit { node in
            if !node.isDirectory {
                result.append(node)
            }
            return true
        }
        return result.sorted { $0.size > $1.size }
    }

    /// Folders at exactly the given depth, largest first. Being siblings or cousins, their sizes never overlap.
    func directories(atDepth depth: Int) -> [FileNode] {
        var level = [self]
        for _ in 0..<depth {
            level = level.flatMap { $0.children.filter(\.isDirectory) }
        }
        return level.sorted { $0.size > $1.size }
    }

    /// Applies a new measurement and updates the ancestors. Pass nil if the object no longer exists.
    func replace(with fresh: FileNode?) {
        let delta = (fresh?.size ?? 0) - size
        var node: FileNode? = self
        while let current = node {
            current.size = max(0, current.size + delta)
            node = current.parent
        }
        if let fresh {
            children = []
            fresh.children.forEach(add)
        } else {
            parent?.children.removeAll { $0 === self }
        }
        var up = parent
        while let current = up {
            current.sortChildren()
            up = current.parent
        }
    }

    static func == (a: FileNode, b: FileNode) -> Bool {
        a === b
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}
