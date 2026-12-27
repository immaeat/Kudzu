import Charts
import SwiftUI

/// Donut chart of the largest objects in the scanned folder.
struct CompositionCard: View {
    private struct Slice: Identifiable {
        let id: String
        let size: Int64
        let color: Color
        /// Nil for the combined "everything else" slice.
        let node: FileNode?
    }

    @Environment(AppModel.self) private var model
    let root: FileNode
    /// Position under the pointer, in the units of the chart values (bytes).
    @State private var angle: Double?

    var body: some View {
        let slices = slices
        Card(title: String(localized: "What is inside"), subtitle: root.path.abbreviatedPath) {
            HStack(spacing: 24) {
                chart(slices, active: slice(at: angle, in: slices))
                legend(slices)
            }
            .frame(maxHeight: .infinity)
        }
    }

    private func chart(_ slices: [Slice], active: Slice?) -> some View {
        Chart(slices) { slice in
            SectorMark(angle: .value("Size", Double(slice.size)), innerRadius: .ratio(0.68), angularInset: 1.5)
                .cornerRadius(3)
                .foregroundStyle(slice.color)
                .opacity(active == nil || active?.id == slice.id ? 1 : 0.35)
                .accessibilityLabel(slice.id)
                .accessibilityValue(slice.size.formattedSize)
        }
        .chartLegend(.hidden)
        .chartAngleSelection(value: $angle)
        .overlay {
            VStack(spacing: 2) {
                Text((active?.size ?? root.size).formattedSize)
                    .font(.title3.weight(.semibold))
                Text(active?.id ?? String(localized: "total"))
                    .secondaryCaption()
                    .lineLimit(1)
            }
            .frame(width: 110)
            .allowsHitTesting(false)
        }
        .frame(width: 180, height: 180)
    }

    private func legend(_ slices: [Slice]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(slices) { slice in
                Button { open(slice) } label: {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(slice.color)
                            .frame(width: 9, height: 9)
                        Text(slice.id)
                            .middleTruncated()
                        Spacer(minLength: 8)
                        Text(slice.size.formattedSize)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .fixedSize()
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(slice.node != nil)
            }
        }
    }

    private var slices: [Slice] {
        let top = root.children.prefix(Theme.series.count)
        var result = zip(top, Theme.series).map { Slice(id: $0.name, size: $0.size, color: $1, node: $0) }
        let rest = root.size - top.reduce(0) { $0 + $1.size }
        if rest > 0 {
            let title = String(localized: "Everything else")
            result.append(Slice(id: title, size: rest, color: Theme.other, node: nil))
        }
        return result
    }

    private func slice(at angle: Double?, in slices: [Slice]) -> Slice? {
        guard let angle else { return nil }
        var sum = 0.0
        return slices.first { slice in
            sum += Double(slice.size)
            return angle <= sum
        }
    }

    private func open(_ slice: Slice) {
        if let node = slice.node {
            model.explore(node)
        }
    }
}
