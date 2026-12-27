import SwiftUI

/// Searchable and sortable table of the largest files in the scanned folder.
struct LargeFilesView: View {
    @Environment(AppModel.self) private var model
    @State private var search = ""
    @State private var selection = Set<FileNode.ID>()
    @State private var sortOrder = [KeyPathComparator(\FileNode.size, order: .reverse)]
    @State private var pendingTrash: [FileNode] = []

    var body: some View {
        let files = files
        Table(files, selection: $selection, sortOrder: $sortOrder) {
            TableColumn("File", value: \.name) { file in
                Label(file.name, systemImage: "doc")
                    .middleTruncated()
                    .help(file.name)
            }
            TableColumn("Folder", value: \.folderPath) { file in
                Text(file.folderPath.abbreviatedPath)
                    .foregroundStyle(.secondary)
                    .middleTruncated()
                    .help(file.folderPath)
            }
            TableColumn("Size", value: \.size) { file in
                Text(file.size.formattedSize)
                    .monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .width(90)
        }
        .contextMenu(forSelectionType: FileNode.ID.self) { ids in
            NodeMenuItems(nodes: files.filter { ids.contains($0.id) }, pendingTrash: $pendingTrash)
        } primaryAction: { ids in
            model.reveal(files.filter { ids.contains($0.id) })
        }
        .onDeleteCommand { trashSelected() }
        .overlay {
            if files.isEmpty {
                if search.isEmpty {
                    ContentUnavailableView("No large files found", systemImage: "doc")
                } else {
                    ContentUnavailableView.search(text: search)
                }
            }
        }
        .searchable(text: $search, prompt: "Name or path")
        .toolbar {
            ToolbarItemGroup {
                Button("Show in Finder", systemImage: "arrow.up.forward.square") { model.reveal(selected) }
                    .help("Show selected items in Finder")
                    .disabled(selected.isEmpty)
                Button("Move to Trash", systemImage: "trash") { trashSelected() }
                    .help("Move selected items to Trash")
                    .disabled(!model.canTrash(selected))
            }
        }
        .trashConfirmation(for: $pendingTrash)
    }

    private var files: [FileNode] {
        let found = search.isEmpty
            ? model.largeFiles
            : model.largeFiles.filter { $0.path.localizedCaseInsensitiveContains(search) }
        return found.sorted(using: sortOrder)
    }

    /// Only what is visible: a file hidden by the search must not be deleted along with the rest.
    private var selected: [FileNode] {
        files.filter { selection.contains($0.id) }
    }

    private func trashSelected() {
        if model.canTrash(selected) {
            pendingTrash = selected
        }
    }
}

private extension FileNode {
    var folderPath: String {
        parent?.path ?? ""
    }
}
