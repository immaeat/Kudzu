import AppKit

/// Interactions with macOS outside the app's own windows.
@MainActor
enum SystemActions {
    static func revealInFinder(_ urls: [URL]) {
        NSWorkspace.shared.activateFileViewerSelecting(urls)
    }

    /// Opens System Settings at Privacy & Security → Full Disk Access.
    static func openFullDiskAccessSettings() {
        let link = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        if let url = URL(string: link) {
            NSWorkspace.shared.open(url)
        }
    }

    /// Shows the folder picker. Returns nil if the user cancels.
    static func pickFolder(prompt: String) -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.prompt = prompt
        return panel.runModal() == .OK ? panel.url : nil
    }

    /// Quits the app and opens it again. Keeps running if the new instance could not be started.
    static func relaunch() {
        Task {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.createsNewApplicationInstance = true
            let opened = try? await NSWorkspace.shared.openApplication(
                at: Bundle.main.bundleURL,
                configuration: configuration
            )
            if opened != nil {
                NSApplication.shared.terminate(nil)
            }
        }
    }
}
