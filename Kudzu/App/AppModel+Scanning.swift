import Foundation

/// What the user can ask to scan.
extension AppModel {
    /// Refreshes the favorites, or the current location if there are none.
    func scan() {
        scan(favorites.paths.isEmpty ? [rootPath] : favorites.paths, includingCleanup: true)
    }

    func scanHome() {
        scan([home], includingCleanup: true, showing: home)
    }

    func scan(_ path: String) {
        scan([path], includingCleanup: false, showing: path)
    }

    /// Refreshes the current location without leaving the screen.
    func rescan() {
        scan([rootPath], includingCleanup: false)
    }

    /// Measures only the places where removable data is usually found.
    func scanCleanup() {
        scan([], includingCleanup: true)
    }

    func chooseFolder() {
        guard let url = SystemActions.pickFolder(prompt: String(localized: "Scan")),
              let path = FolderLocation.path(for: url) else { return }
        scan(path)
    }
}
