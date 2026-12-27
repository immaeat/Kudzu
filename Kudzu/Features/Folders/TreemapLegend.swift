import SwiftUI

/// Meaning of the treemap colors: one row, or two when the window is narrow.
struct TreemapLegend: View {
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                sizes(SizeClass.allCases)
                other
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 16) {
                    sizes([.tiny, .small, .medium])
                }
                HStack(spacing: 16) {
                    sizes([.large, .huge])
                    other
                }
            }
        }
        .lineLimit(1)
    }

    private var other: some View {
        LegendDot(color: Theme.other, text: String(localized: "Small files and folders"))
    }

    private func sizes(_ classes: [SizeClass]) -> some View {
        ForEach(classes, id: \.self) { LegendDot(color: $0.color, text: $0.title) }
    }
}
