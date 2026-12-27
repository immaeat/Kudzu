extension CleanupOutcome {
    private static let shownFailures = 5

    /// Text of the alert shown after a cleanup.
    var summary: String {
        var parts: [String] = []
        if deletedBytes > 0 {
            parts.append(String(localized: "Deleted: \(deletedBytes.formattedSize)"))
        }
        if trashedBytes > 0 {
            parts
                .append(
                    String(
                        localized: "Moved to Trash: \(trashedBytes.formattedSize). The space will be freed once the Trash is emptied."
                    )
                )
        }
        if !failures.isEmpty {
            let shown = failures.prefix(Self.shownFailures).joined(separator: "\n")
            parts.append(String(localized: "Could not delete (\(failures.count)):\n") + shown)
        }
        return parts.isEmpty ? String(localized: "There was nothing to delete") : parts.joined(separator: "\n\n")
    }
}
