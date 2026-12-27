import SwiftUI

/// Folder with its size and, for favorites, how much the size has changed.
struct LocationRow: View {
    @Environment(AppModel.self) private var model
    let path: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 1) {
                Text(model.title(of: path))
                    .middleTruncated()
                Text(details)
                    .secondaryCaption()
                    .lineLimit(1)
            }
        } icon: {
            Image(systemName: model.missing.contains(path) ? "questionmark.folder" : "folder")
        }
        .help([path.abbreviatedPath, details].joined(separator: "\n"))
    }

    private var details: String {
        if model.missing.contains(path) {
            return String(localized: "Folder unavailable")
        }
        guard let size = model.size(of: path) else { return String(localized: "Not scanned yet") }
        guard model.favorites.contains(path), let change = model.favorites.history(of: path)?.change else {
            return size.formattedSize
        }
        return "\(size.formattedSize) · \(change.summary)"
    }
}
