import Foundation

/// Decides whether a path may be deleted. Has no side effects, so every rule can be tested safely.
///
/// This is the last line of defence: `Cleaner` consults it for every object, whatever the UI allowed.
/// To protect another location, add it to `protectedFolders` or `protectedTrees`.
struct DeletionPolicy {
    enum Refusal: LocalizedError, Equatable {
        case outsideHome, protected, symlink

        var errorDescription: String? {
            switch self {
            case .outsideHome: String(localized: "The folder is outside your home folder — open it in Finder")
            case .protected:
                String(localized: "This is an important folder or data managed by another app — deletion is disabled")
            case .symlink: String(localized: "The path goes through a symbolic link")
            }
        }
    }

    let home: String

    /// The folders themselves are protected; objects inside them may be deleted.
    private static let protectedFolders: Set<String> = [
        "Library", "Desktop", "Documents", "Downloads", "Movies", "Music", "Pictures",
        "Public", "Applications", TrashFolder.name, ".config", ".local",
    ]

    /// Protected together with everything inside. The folders leading to them are protected too,
    /// because deleting one would take the tree with it.
    private static let protectedTrees = [
        ".ssh", ".gnupg", ".aws", ".kube", "Library/Keychains",
        // Managed by the owning apps: deleting individual files corrupts their state.
        "Library/Containers/com.docker.docker", "Library/Developer/CoreSimulator/Devices",
        "Library/Application Support/MobileSync/Backup",
    ]

    /// Throws a `Refusal` if the path must not be deleted, or a file error if it cannot be resolved.
    func validate(_ path: String) throws {
        guard path.hasPrefix(home + "/") else { throw Refusal.outsideHome }
        let parts = path.dropFirst(home.count + 1).split(separator: "/")
        // The scanner produces normalized paths, so "." or ".." here means something went wrong.
        guard !parts.isEmpty, !parts.contains(where: { $0 == "." || $0 == ".." }) else { throw Refusal.outsideHome }
        let relative = parts.joined(separator: "/")

        if Self.protectedFolders.contains(relative) {
            throw Refusal.protected
        }
        // Direct children of ~/Library (Caches, Preferences, …) are system-defined containers.
        if parts.count == 2, parts[0] == "Library" {
            throw Refusal.protected
        }
        let overlapsProtectedTree = Self.protectedTrees.contains { tree in
            relative == tree || relative.hasPrefix(tree + "/") || tree.hasPrefix(relative + "/")
        }
        if overlapsProtectedTree {
            throw Refusal.protected
        }

        // The parent must really be where the path says; otherwise a symlink could lead to someone else's data.
        // The last component is not resolved: deleting a symlink itself is harmless.
        guard let realParent = (path as NSString).deletingLastPathComponent.realPath,
              let realHome = home.realPath else { throw CocoaError(.fileNoSuchFile) }
        let expected = ([realHome] + parts.dropLast().map(String.init)).joined(separator: "/")
        guard realParent == expected else { throw Refusal.symlink }
    }
}
