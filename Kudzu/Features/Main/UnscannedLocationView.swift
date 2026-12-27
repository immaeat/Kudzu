import SwiftUI

/// Shown for a selected location that has not been scanned since launch.
struct UnscannedLocationView: View {
    @Environment(AppModel.self) private var model
    let path: String

    var body: some View {
        let isMissing = model.missing.contains(path)
        ContentUnavailableView {
            Label(model.title(of: path), systemImage: isMissing ? "questionmark.folder" : "folder")
        } description: {
            Text(
                isMissing
                    ? "Folder not found. It may have been deleted, or its disk is disconnected."
                    : "Scan the folder to see its contents."
            )
        } actions: {
            Button("Scan", systemImage: "arrow.clockwise") { model.scan(path) }
                .buttonStyle(.borderedProminent)
                .actionButtons()
        }
    }
}
