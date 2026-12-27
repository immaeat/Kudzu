/// Tool folders in `~/.cache`.
///
/// Some programs keep models or settings there, so only tools known to rebuild their cache are considered safe.
struct DotCacheDetector: CleanupDetector {
    /// Relative to the home folder.
    static let path = ".cache"

    private static let rebuildable: Set<String> = [
        "pip", "uv", "node", "yarn", "pnpm", "ms-playwright", "puppeteer", "go-build", "pre-commit", "deno",
        "typescript",
    ]

    func items(in root: FileNode, home: String) -> [CleanupItem] {
        let caches = root.find(path: home + "/" + Self.path)?.children ?? []
        return caches.map { node in
            let isRebuildable = Self.rebuildable.contains(node.name)
            return CleanupItem(
                node: node,
                title: ".cache / \(node.name)",
                group: isRebuildable ? .developer : .review,
                hint: isRebuildable ? nil : String(localized: "Check what the app keeps here")
            )
        }
    }
}
