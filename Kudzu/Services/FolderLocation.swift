import Foundation

/// Turns what the user picked into a path the app can scan.
enum FolderLocation {
    /// The path to scan for a picked folder, or nil if it is not a folder.
    static func path(for url: URL) -> String? {
        // The scanner does not follow symlinks, so resolve them here.
        guard let path = url.path.realPath else { return nil }
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory), isDirectory.boolValue else {
            return nil
        }
        // "/" is a separate read-only system volume; user data lives on the Data volume.
        return path == "/" ? DataVolume.path : path
    }
}
