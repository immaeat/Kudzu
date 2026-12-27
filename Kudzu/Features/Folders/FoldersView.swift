import SwiftUI

/// Contents of one folder as a treemap and a list, with breadcrumbs for navigation.
struct FoldersView: View {
    let folder: FileNode
    /// Shared by the treemap and the list, so hovering one highlights the other.
    @State private var hovered: FileNode?
    /// Nodes awaiting the user's confirmation to be moved to the Trash.
    @State private var pendingTrash: [FileNode] = []
    @State private var selection = Set<FileNode.ID>()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FolderHeader(folder: folder)
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    TreemapView(folder: folder, selection: selection, hovered: $hovered, pendingTrash: $pendingTrash)
                    TreemapLegend()
                }
                FolderList(folder: folder, selection: $selection, hovered: $hovered, pendingTrash: $pendingTrash)
                    .frame(width: 330)
            }
        }
        .padding(20)
        .trashConfirmation(for: $pendingTrash)
        .onChange(of: folder) { selection = [] }
    }
}
