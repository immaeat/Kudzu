import Foundation

/// The volume holding user data. macOS merges it into "/", so the same folder has two paths:
/// `/Users/me` and `/System/Volumes/Data/Users/me`.
enum DataVolume {
    static let path = "/System/Volumes/Data"

    /// The home folder's path as it appears in a tree scanned from `root`.
    ///
    /// Everything that compares paths with the home folder, including `DeletionPolicy`, must use this spelling.
    /// Returns `home` unchanged unless both paths are proven to be the same folder.
    static func home(_ home: String, inTreeAt root: String) -> String {
        guard root == path || root.hasPrefix(path + "/"), !home.hasPrefix(path + "/") else { return home }
        let alias = path + home
        return isSameFile(home, alias) ? alias : home
    }

    /// The path as the user knows it, without the Data volume prefix.
    static func canonical(_ target: String) -> String {
        target.hasPrefix(path + "/") ? String(target.dropFirst(path.count)) : target
    }

    /// Both ways the same object may be spelled in different trees.
    static func spellings(of target: String) -> [String] {
        let short = canonical(target)
        return [short, path + short]
    }

    private static func isSameFile(_ first: String, _ second: String) -> Bool {
        var a = stat(), b = stat()
        guard lstat(first, &a) == 0, lstat(second, &b) == 0 else { return false }
        return a.st_dev == b.st_dev && a.st_ino == b.st_ino
    }
}
