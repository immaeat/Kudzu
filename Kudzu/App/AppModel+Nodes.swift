/// Actions on files and folders shown on any screen.
extension AppModel {
    func reveal(_ nodes: [FileNode]) {
        SystemActions.revealInFinder(nodes.map(\.url))
    }

    /// Why the node cannot be deleted, or nil if it can.
    func refusal(for node: FileNode) -> String? {
        do {
            let path = node.path
            try DeletionPolicy(home: DataVolume.home(home, inTreeAt: path)).validate(path)
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    /// Whether all the nodes can be moved to the Trash right now.
    func canTrash(_ nodes: [FileNode]) -> Bool {
        !isBusy && !nodes.isEmpty && nodes.allSatisfy { refusal(for: $0) == nil }
    }

    func moveToTrash(_ nodes: [FileNode]) {
        run(nodes.map { CleanupJob(node: $0, mode: .trash) })
    }
}
