import SwiftUI

/// Folder that has grown, with its old and new sizes.
struct GrowthRow: View {
    @Environment(AppModel.self) private var model
    let folder: GrownFolder
    /// Growth relative to the largest one in the list.
    let fraction: Double

    var body: some View {
        Button { model.explore(folder.node) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(folder.node.displayName)
                        .middleTruncated()
                    Text(folder.node.path.abbreviatedPath)
                        .secondaryCaption()
                        .middleTruncated()
                }
                Spacer(minLength: 0)
                Text(sizes)
                    .secondaryCaption()
                    .monospacedDigit()
                    .fixedSize()
                ShareBar(fraction: fraction, height: 6)
                    .frame(width: 140)
                Text(folder.growth.formattedDifference)
                    .monospacedDigit()
                    .frame(width: 90, alignment: .trailing)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help("Open on map\n\(folder.node.path)")
    }

    private var sizes: String {
        guard let oldSize = folder.oldSize else {
            return String(localized: "new or was under \(FolderSnapshot.minSize.formattedSize)")
        }
        return "\(oldSize.formattedSize) → \(folder.node.size.formattedSize)"
    }
}
