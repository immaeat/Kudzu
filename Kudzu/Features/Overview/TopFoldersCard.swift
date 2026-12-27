import SwiftUI

/// Bar chart of the largest folders at the chosen nesting level.
struct TopFoldersCard: View {
    private static let shownFolders = 15

    let root: FileNode
    @Binding var depth: Int
    @Binding var pendingTrash: [FileNode]

    var body: some View {
        let folders = Array(root.directories(atDepth: depth).prefix(Self.shownFolders))
        let largest = Double(max(folders.first?.size ?? 1, 1))
        Card(
            title: String(localized: "Largest folders"),
            subtitle: String(localized: "Click to open a folder on the map, right-click for actions")
        ) {
            Picker("Nesting level", selection: $depth) {
                ForEach(1...6, id: \.self) { level in
                    Text("\(level)")
                        .tag(level)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 380)

            if folders.isEmpty {
                Text("No large folders at this level")
                    .foregroundStyle(.secondary)
            }
            VStack(spacing: 2) {
                ForEach(folders) { folder in
                    FolderBar(folder: folder, rootPath: root.path, fraction: Double(folder.size) / largest)
                        .nodeContextMenu(for: folder, pendingTrash: $pendingTrash)
                }
            }
        }
    }
}

private struct FolderBar: View {
    @Environment(AppModel.self) private var model
    let folder: FileNode
    let rootPath: String
    let fraction: Double
    @State private var isHovered = false

    var body: some View {
        Button { model.explore(folder) } label: {
            HStack(spacing: 12) {
                Text(folder.path.dropFirst(rootPath.count + 1))
                    .middleTruncated()
                    .frame(width: 290, alignment: .leading)
                ShareBar(fraction: fraction)
                Text(folder.size.formattedSize)
                    .monospacedDigit()
                    .frame(width: 84, alignment: .trailing)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(isHovered ? Color.primary.opacity(0.06) : .clear, in: .rect(cornerRadius: 6))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .help(folder.path)
    }
}
