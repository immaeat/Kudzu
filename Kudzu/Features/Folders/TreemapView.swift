import SwiftUI

/// Treemap of a folder's direct children, colored by size.
struct TreemapView: View {
    private struct Tile: Identifiable {
        let id: Int
        /// Nil for the tile that combines all small objects.
        let node: FileNode?
        let size: Int64
        let rect: CGRect
    }

    /// More tiles than this would be too small to read; the rest is merged into one.
    private static let maxTiles = 60
    private static let gap: CGFloat = 2

    let folder: FileNode
    /// Nodes selected in the list next to the map.
    let selection: Set<FileNode.ID>
    @Binding var hovered: FileNode?
    @Binding var pendingTrash: [FileNode]

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                ForEach(tiles(in: proxy.size)) { tile in
                    TreemapTile(
                        node: tile.node,
                        size: tile.size,
                        area: tile.rect.size,
                        isSelected: tile.node.map { selection.contains($0.id) } ?? false,
                        hovered: $hovered,
                        pendingTrash: $pendingTrash
                    )
                    .frame(
                        width: max(0, tile.rect.width - Self.gap),
                        height: max(0, tile.rect.height - Self.gap)
                    )
                    .offset(x: tile.rect.minX, y: tile.rect.minY)
                }
            }
        }
    }

    private func tiles(in size: CGSize) -> [Tile] {
        let shown = folder.children.filter { $0.size > 0 }.prefix(Self.maxTiles)
        var entries: [(node: FileNode?, size: Int64)] = shown.map { ($0, $0.size) }
        let rest = folder.size - shown.reduce(0) { $0 + $1.size }
        if rest > 0 {
            entries.append((nil, rest))
        }
        entries.sort { $0.size > $1.size }
        let rects = TreemapLayout.rects(
            for: entries.map { Double($0.size) },
            in: CGRect(origin: .zero, size: size)
        )
        return zip(entries, rects).enumerated().map { index, tile in
            Tile(id: index, node: tile.0.node, size: tile.0.size, rect: tile.1)
        }
    }
}
