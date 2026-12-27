import SwiftUI

/// Breadcrumbs, size and actions of the folder on the map.
struct FolderHeader: View {
    @Environment(AppModel.self) private var model
    let folder: FileNode

    var body: some View {
        HStack(spacing: 8) {
            Button("Up one level", systemImage: "chevron.up") { model.currentFolder = folder.parent }
                .labelStyle(.iconOnly)
                .disabled(folder.parent == nil)
                .help("Up one level (⌘↑)")
                .keyboardShortcut(.upArrow, modifiers: .command)
            breadcrumbs
            Text(folder.size.formattedSize)
                .font(.title3.weight(.semibold))
            Button("Show in Finder", systemImage: "folder") { model.reveal([folder]) }
        }
        .actionButtons()
        .fixedSize(horizontal: false, vertical: true)
    }

    private var breadcrumbs: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 4) {
                ForEach(folder.ancestors) { node in
                    if node.parent != nil {
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    Button(node.displayName) { model.currentFolder = node }
                        .buttonStyle(.plain)
                        .fontWeight(node == folder ? .semibold : .regular)
                        .foregroundStyle(node == folder ? .primary : .secondary)
                }
            }
        }
        .scrollIndicators(.never)
    }
}
