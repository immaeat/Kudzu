import SwiftUI

/// How much space each cleanup group takes, with a link to the cleanup screen.
struct CleanupSummaryCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Card(
            title: String(localized: "Can be freed up"),
            subtitle: String(localized: "Caches, logs and dependencies that will be recreated")
        ) {
            if model.hasCleanupData {
                Text(model.cleanup.safeSize.formattedSize)
                    .font(.largeTitle.weight(.semibold))
                groupBars
                Spacer(minLength: 0)
                Button("Go to cleanup", systemImage: "sparkles") { model.show(.cleanup) }
                    .buttonStyle(.borderedProminent)
                    .actionButtons()
            } else {
                Text("This will not take long: only the Trash, caches and other known places are scanned.")
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Button("Check", systemImage: "magnifyingglass") { model.scanCleanup() }
                    .buttonStyle(.borderedProminent)
                    .actionButtons()
            }
        }
    }

    private var groupBars: some View {
        let groups = groups
        let largest = Double(max(groups.map(\.size).max() ?? 1, 1))
        return VStack(spacing: 9) {
            ForEach(groups, id: \.group) { group, size in
                HStack(spacing: 10) {
                    Image(systemName: group.icon)
                        .frame(width: 20)
                    Text(group.title)
                        .lineLimit(1)
                        .frame(width: 150, alignment: .leading)
                    ShareBar(
                        fraction: Double(size) / largest,
                        color: group == .caches || group == .developer ? .accentColor : Theme.other
                    )
                    Text(size.formattedSize)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .frame(width: 78, alignment: .trailing)
                }
            }
        }
    }

    /// Non-empty groups. Everything that needs a look goes to "review", so the other rows add up to the headline.
    private var groups: [(group: CleanupGroup, size: Int64)] {
        CleanupGroup.allCases
            .map { group in
                let items = model.cleanup.items.filter { ($0.needsReview ? .review : $0.group) == group }
                return (group, items.totalSize)
            }
            .filter { $0.size > 0 }
    }
}
