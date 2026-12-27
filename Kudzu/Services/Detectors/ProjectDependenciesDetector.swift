import Foundation

/// Dependency and build folders inside the user's own projects.
struct ProjectDependenciesDetector: CleanupDetector {
    /// Dependency folder → sibling file proving that the folder can be restored.
    private static let markers = [
        "node_modules": "package.json",
        "Pods": "Podfile",
        ".build": "Package.swift",
    ]

    func items(in root: FileNode, home: String) -> [CleanupItem] {
        guard !Self.isInsideInstalledSoftware(root.path, home: home) else { return [] }
        var result: [CleanupItem] = []
        root.visit { node in
            guard node.isDirectory else { return false }
            guard node !== root, let project = node.parent else { return true }

            if let marker = Self.markers[node.name] {
                // The marker is usually too small to have a node in the tree, so check the disk.
                if node.path.hasPrefix(home + "/"),
                   FileManager.default.fileExists(atPath: project.path + "/" + marker) {
                    result.append(CleanupItem(
                        node: node,
                        title: "\(project.displayName) / \(node.name)",
                        group: .developer
                    ))
                }
                // Nested dependencies are already part of this folder.
                return false
            }
            return !Self.belongsToInstalledSoftware(node, home: home)
        }
        return result
    }

    /// The scanned folder itself may lie inside one of the places skipped below.
    private static func isInsideInstalledSoftware(_ path: String, home: String) -> Bool {
        if path == home + "/Library" || path.hasPrefix(home + "/Library/") {
            return true
        }
        let relative = path.hasPrefix(home + "/") ? String(path.dropFirst(home.count)) : path
        return relative.split(separator: "/").contains {
            $0.hasPrefix(".") || $0.hasSuffix(".app") || markers[String($0)] != nil
        }
    }

    /// In hidden folders, `~/Library` and app bundles, dependencies are part of installed programs, not projects.
    private static func belongsToInstalledSoftware(_ node: FileNode, home: String) -> Bool {
        node.name.hasPrefix(".") || node.name.hasSuffix(".app") || node.path == home + "/Library"
    }
}
