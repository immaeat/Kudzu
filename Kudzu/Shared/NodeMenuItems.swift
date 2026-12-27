import SwiftUI

/// Items of the standard context menu for one or several files and folders.
///
/// Choosing "Move to Trash" only sets `pendingTrash`; pair it with `trashConfirmation(for:)`.
struct NodeMenuItems: View {
    @Environment(AppModel.self) private var model
    let nodes: [FileNode]
    @Binding var pendingTrash: [FileNode]

    var body: some View {
        if !nodes.isEmpty {
            Button("Show in Finder", systemImage: "folder") { model.reveal(nodes) }
            if nodes.count == 1, let node = nodes.first, node.isDirectory {
                Button("Open on map", systemImage: "square.grid.2x2") { model.explore(node) }
                Button("Add to favorites", systemImage: "star") { model.addFavorites([node.url]) }
                    .disabled(model.isBusy || model.favorites.contains(node.path))
            }
            Divider()
            Button("Move to Trash…", systemImage: "trash", role: .destructive) { pendingTrash = nodes }
                .disabled(!model.canTrash(nodes))
        }
    }
}

extension View {
    /// Adds the standard context menu of a file or folder.
    func nodeContextMenu(for node: FileNode, pendingTrash: Binding<[FileNode]>) -> some View {
        contextMenu { NodeMenuItems(nodes: [node], pendingTrash: pendingTrash) }
    }
}
