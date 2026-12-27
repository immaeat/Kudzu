import SwiftUI

/// Free space indicator at the bottom of the sidebar.
struct SidebarDisk: View {
    let disk: DiskUsage

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(disk.free.formattedSize) free")
                .font(.callout.weight(.medium))
            ProgressView(value: Double(disk.used), total: Double(max(disk.total, 1)))
                .accessibilityLabel("Disk space used")
            Text("of \(disk.total.formattedSize)")
                .secondaryCaption()
        }
    }
}
