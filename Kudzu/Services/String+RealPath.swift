import Foundation

extension String {
    /// The path with all symbolic links resolved, or nil if nothing exists there.
    var realPath: String? {
        guard let resolved = realpath(self, nil) else { return nil }
        defer { free(resolved) }
        return String(cString: resolved)
    }
}
