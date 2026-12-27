import SwiftUI

/// Direct children of a folder, largest first.
struct FolderList: View {
    @Environment(AppModel.self) private var model
    let folder: FileNode
    @Binding var selection: Set<FileNode.ID>
    @Binding var hovered: FileNode?
    @Binding var pendingTrash: [FileNode]

    var body: some View {
        List(selection: $selection) {
            ForEach(folder.children) { node in
                FolderListRow(
                    node: node,
                    fraction: Double(node.size) / Double(max(folder.size, 1)),
                    hovered: $hovered,
                    pendingTrash: $pendingTrash
                )
            }
            if folder.remainder > 0 {
                LabeledContent("Small files and folders", value: folder.remainder.formattedSize)
                    .foregroundStyle(.secondary)
                    .selectionDisabled()
            }
        }
        .listStyle(.bordered(alternatesRowBackgrounds: true))
        .contextMenu(forSelectionType: FileNode.ID.self) { ids in
            NodeMenuItems(nodes: nodes(ids), pendingTrash: $pendingTrash)
        } primaryAction: { ids in
            // Double click or Return.
            open(nodes(ids))
        }
        .onDeleteCommand {
            let selected = nodes(selection)
            if model.canTrash(selected) {
                pendingTrash = selected
            }
        }
    }

    private func nodes(_ ids: Set<FileNode.ID>) -> [FileNode] {
        folder.children.filter { ids.contains($0.id) }
    }

    private func open(_ nodes: [FileNode]) {
        if nodes.count == 1 {
            model.explore(nodes[0])
        } else {
            model.reveal(nodes)
        }
    }
}

private struct FolderListRow: View {
    @Environment(AppModel.self) private var model
    let node: FileNode
    /// Share of the folder the node takes.
    let fraction: Double
    @Binding var hovered: FileNode?
    @Binding var pendingTrash: [FileNode]

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: node.icon)
                .foregroundStyle(.secondary)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 4) {
                // The buttons only take space from the name: the bar must keep its scale while hovered.
                HStack(spacing: 8) {
                    Text(node.name)
                        .middleTruncated()
                    Spacer(minLength: 0)
                    if hovered == node {
                        // Fixed height, so that the row does not grow either.
                        NodeActionButtons(node: node, pendingTrash: $pendingTrash)
                            .frame(height: 16)
                    }
                }
                ShareBar(fraction: fraction, color: SizeClass(size: node.size).color, height: 4)
            }
            Text(node.size.formattedSize)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 74, alignment: .trailing)
        }
        .padding(.vertical, 3)
        .contentShape(.rect)
        .tracksHover(of: node, in: $hovered)
        .accessibilityAction(named: "Open") { model.explore(node) }
    }
}
