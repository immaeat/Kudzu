/// A single deletion request.
struct CleanupJob {
    let node: FileNode
    /// Captured up front: a node's computed path breaks once the node is detached from the tree.
    let path: String
    let keepsFolder: Bool
    let mode: DeletionMode

    init(node: FileNode, keepsFolder: Bool = false, mode: DeletionMode) {
        self.node = node
        self.path = node.path
        self.keepsFolder = keepsFolder
        self.mode = mode
    }

    /// Returns nil for items that must be cleaned with their own tool.
    init?(item: CleanupItem, requestedMode: DeletionMode) {
        guard !item.manualOnly else { return nil }
        self.init(
            node: item.node,
            keepsFolder: item.keepsFolder,
            mode: item.deletionMode(requested: requestedMode)
        )
    }
}
