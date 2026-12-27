import SwiftUI

/// One group of the cleanup screen; long groups are collapsed at first.
struct CleanupGroupSection: View {
    @Environment(AppModel.self) private var model
    let group: CleanupGroup
    /// Items of the group, largest first.
    let items: [CleanupItem]
    @Binding var isExpanded: Bool

    var body: some View {
        let largest = Double(max(items.first?.node.size ?? 1, 1))
        Section {
            ForEach(isExpanded ? items : Array(items.prefix(group.collapsedCount))) { item in
                CleanupItemRow(item: item, fraction: Double(item.node.size) / largest)
            }
            if items.count > group.collapsedCount {
                Button(isExpanded ? "Show less" : "Show all (\(items.count))") { isExpanded.toggle() }
                    .buttonStyle(.link)
            }
        } header: {
            header
        } footer: {
            Text(group.explanation)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Label(group.title, systemImage: group.icon)
            Spacer()
            let selectedSize = items.filter { model.cleanup.selection.contains($0.id) }.totalSize
            if selectedSize > 0 {
                Text("\(selectedSize.formattedSize) selected")
                    .secondaryCaption()
            }
            Text(items.totalSize.formattedSize)
                .monospacedDigit()
        }
    }
}
