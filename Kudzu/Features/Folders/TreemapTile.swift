import SwiftUI

/// Tile of the treemap; opens its node when clicked.
struct TreemapTile: View {
    /// Tiles smaller than this cannot fit a label.
    private static let minLabeledArea = CGSize(width: 64, height: 38)

    @Environment(AppModel.self) private var model
    /// Nil for the tile that combines all small objects.
    let node: FileNode?
    let size: Int64
    let area: CGSize
    let isSelected: Bool
    @Binding var hovered: FileNode?
    @Binding var pendingTrash: [FileNode]

    private var name: String {
        node?.name ?? String(localized: "Small files")
    }

    private var sizeClass: SizeClass {
        SizeClass(size: size)
    }

    var body: some View {
        if let node {
            Button { model.explore(node) } label: { tile }
                .buttonStyle(.plain)
                .tracksHover(of: node, in: $hovered)
                .nodeContextMenu(for: node, pendingTrash: $pendingTrash)
        } else {
            tile
        }
    }

    private var tile: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(node == nil ? Theme.other : sizeClass.color)
            .brightness(node != nil && hovered == node ? 0.1 : 0)
            .overlay(alignment: .topLeading) {
                if area.width > Self.minLabeledArea.width, area.height > Self.minLabeledArea.height {
                    label
                }
            }
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(.primary, lineWidth: 3)
                }
            }
            .contentShape(.rect)
            .help("\(name) — \(size.formattedSize)")
            .accessibilityElement()
            .accessibilityLabel("\(name), \(size.formattedSize)")
    }

    private var label: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(name)
                .font(.callout.weight(.medium))
                .middleTruncated()
            // The icon gives way when the size would not fit next to it.
            ViewThatFits(in: .horizontal) {
                if let node {
                    HStack(spacing: 4) {
                        Image(systemName: node.icon)
                            .imageScale(.small)
                        Text(size.formattedSize)
                    }
                }
                Text(size.formattedSize)
            }
            .font(.caption)
            .lineLimit(1)
        }
        .foregroundStyle(node == nil ? Color.primary : sizeClass.labelColor)
        .padding(7)
    }
}
