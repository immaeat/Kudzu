import SwiftUI

/// Cleanup item with a checkbox, its size and buttons to look at the contents.
struct CleanupItemRow: View {
    @Environment(AppModel.self) private var model
    let item: CleanupItem
    /// Size relative to the largest item of the group.
    let fraction: Double

    var body: some View {
        HStack(spacing: 12) {
            checkbox
            Spacer(minLength: 0)
            if item.group == .developer, item.needsReview {
                Image(systemName: "eye")
                    .foregroundStyle(.secondary)
                    .help("Review before deleting")
                    .accessibilityLabel("Review before deleting")
            }
            ShareBar(fraction: fraction, height: 6)
                .frame(width: 160)
            Text(item.node.size.formattedSize)
                .monospacedDigit()
                .frame(width: 84, alignment: .trailing)
            buttons
        }
    }

    private var checkbox: some View {
        Toggle(isOn: isSelected) {
            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .middleTruncated()
                Text(item.hint ?? item.node.path.abbreviatedPath)
                    .secondaryCaption()
                    .middleTruncated()
            }
        }
        .toggleStyle(.checkbox)
        .disabled(item.manualOnly)
        .help(item.manualOnly ? String(localized: "Can only be deleted manually\n\(item.node.path)") : item.node.path)
    }

    private var buttons: some View {
        Group {
            Button("Open on map", systemImage: "square.grid.2x2") { model.explore(item.node) }
                .help("View contents")
            Button("Show in Finder", systemImage: "arrow.up.forward.square") { model.reveal([item.node]) }
                .help("Show in Finder")
        }
        .buttonStyle(.borderless)
        .labelStyle(.iconOnly)
    }

    private var isSelected: Binding<Bool> {
        Binding(
            get: { model.cleanup.selection.contains(item.id) },
            set: { isSelected in
                if isSelected {
                    model.cleanup.selection.insert(item.id)
                } else {
                    model.cleanup.selection.remove(item.id)
                }
            }
        )
    }
}
