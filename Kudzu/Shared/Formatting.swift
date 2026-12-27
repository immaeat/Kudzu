import Foundation

extension Int64 {
    /// Byte count in the same decimal units Finder uses.
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: self, countStyle: .file)
    }

    /// Difference of two sizes with an explicit sign, for example "+4.2 GB".
    var formattedDifference: String {
        (self > 0 ? "+" : "−") + abs(self).formattedSize
    }
}

extension String {
    var lastPathComponent: String {
        (self as NSString).lastPathComponent
    }

    /// Path with the home folder replaced by "~".
    var abbreviatedPath: String {
        (self as NSString).abbreviatingWithTildeInPath
    }
}
