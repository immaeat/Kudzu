import SwiftUI

/// How the scanned folder relates to the whole disk.
struct DiskCard: View {
    /// Below this, purgeable space is not worth mentioning.
    private static let minPurgeable: Int64 = 1_000_000_000

    let disk: DiskUsage
    /// Size of the scanned folder.
    let scanned: Int64

    /// The scan and the volume statistics are taken at different moments, so they may disagree slightly.
    private var inside: Int64 {
        min(scanned, disk.used)
    }

    private var rest: Int64 {
        disk.used - inside
    }

    var body: some View {
        Card {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Free")
                        .foregroundStyle(.secondary)
                    Text(disk.free.formattedSize)
                        .font(.largeTitle.weight(.semibold))
                }
                Spacer()
                status
            }
            bar
            legend
        }
    }

    private var status: some View {
        let share = disk.total > 0 ? Double(disk.free) / Double(disk.total) : 0
        let (text, icon, color): (String, String, Color) = switch share {
        case ..<0.05: (String(localized: "Almost out of space"), "exclamationmark.octagon.fill", .red)
        case ..<0.15: (String(localized: "Low on space"), "exclamationmark.triangle.fill", .yellow)
        default: (String(localized: "Plenty of space"), "checkmark.circle.fill", .green)
        }
        return HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text("\(text) · \(share.formatted(.percent.precision(.fractionLength(0)))) free")
        }
        .font(.callout)
    }

    private var bar: some View {
        GeometryReader { proxy in
            let unit = max(0, proxy.size.width - 4) / Double(max(disk.total, 1))
            HStack(spacing: 2) {
                Rectangle()
                    .fill(Theme.folder)
                    .frame(width: Double(inside) * unit)
                    .help("Scanned folder: \(inside.formattedSize)")
                Rectangle()
                    .fill(Theme.other)
                    .frame(width: Double(rest) * unit)
                    .help("Everything else on the disk: \(rest.formattedSize)")
                Rectangle()
                    .fill(Theme.track)
                    .help("Free: \(disk.free.formattedSize)")
            }
        }
        .frame(height: 22)
        .clipShape(.rect(cornerRadius: 5))
    }

    private var legend: some View {
        HStack(spacing: 18) {
            LegendDot(
                color: Theme.folder,
                text: String(localized: "Scanned folder — \(inside.formattedSize)")
            )
            LegendDot(
                color: Theme.other,
                text: String(localized: "System and everything else — \(rest.formattedSize)")
            )
            LegendDot(
                color: Theme.track,
                text: String(localized: "Free — \(disk.free.formattedSize)")
            )
            Spacer()
            if disk.purgeable > Self.minPurgeable {
                Text("macOS can free up another \(disk.purgeable.formattedSize)")
                    .secondaryCaption()
            }
        }
    }
}
