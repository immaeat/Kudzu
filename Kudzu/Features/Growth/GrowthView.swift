import SwiftUI

/// Folders that have grown since an earlier scan of the same location.
struct GrowthView: View {
    @Environment(AppModel.self) private var model
    @State private var pendingTrash: [FileNode] = []

    var body: some View {
        if let growth = model.growth {
            content(growth)
        } else {
            ContentUnavailableView {
                Label("Nothing to compare with yet", systemImage: "chart.line.uptrend.xyaxis")
            } description: {
                Text("Folder sizes are saved with every scan. Scan this folder again later to see what has grown.")
            } actions: {
                Button("Scan again", systemImage: "arrow.clockwise") { model.rescan() }
                    .buttonStyle(.borderedProminent)
                    .actionButtons()
                    .disabled(model.isBusy)
            }
        }
    }

    private func content(_ growth: FolderGrowth) -> some View {
        Form {
            comparison(growth)
            folders(growth.folders)
        }
        .formStyle(.grouped)
        .trashConfirmation(for: $pendingTrash)
    }

    private func comparison(_ growth: FolderGrowth) -> some View {
        Section {
            Picker("Compare with", selection: baseline(of: growth)) {
                ForEach(model.baselines.reversed(), id: \.self) { date in
                    Text(date.formatted(.dateTime.day().month(.wide).hour().minute()))
                        .tag(date)
                }
            }
            LabeledContent(
                "Entire folder",
                value: growth.total == 0 ? String(localized: "no change") : growth.total.formattedDifference
            )
        } footer: {
            if growth.hadLessAccess {
                Label(
                    "Some folders could not be read last time, so the growth may be overstated.",
                    systemImage: "exclamationmark.triangle"
                )
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func folders(_ folders: [GrownFolder]) -> some View {
        let largest = Double(max(folders.first?.growth ?? 1, 1))
        return Section("What has grown") {
            if folders.isEmpty {
                Text("No folder has grown by more than \(FolderGrowth.minGrowth.formattedSize)")
                    .foregroundStyle(.secondary)
            }
            ForEach(folders) { folder in
                GrowthRow(folder: folder, fraction: Double(folder.growth) / largest)
                    .nodeContextMenu(for: folder.node, pendingTrash: $pendingTrash)
            }
        }
    }

    private func baseline(of growth: FolderGrowth) -> Binding<Date> {
        Binding(
            get: { growth.since },
            set: { model.compare(with: $0) }
        )
    }
}
