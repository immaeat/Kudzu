import SwiftUI

/// Live progress of the running scan.
struct ScanningView: View {
    let session: ScanSession

    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .controlSize(.large)
            Text(session.title)
                .font(.headline)
            Text(session.progress.bytes.formattedSize)
                .font(.largeTitle.weight(.semibold))
                .monospacedDigit()
            Text("Items checked: \(session.progress.items.formatted())")
                .monospacedDigit()
                .foregroundStyle(.secondary)
            Text(session.progress.currentPath)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .middleTruncated()
                .frame(maxWidth: 420)
            Button("Cancel scan", systemImage: "xmark") { session.cancel() }
                .actionButtons()
        }
    }
}
