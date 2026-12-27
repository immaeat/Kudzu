import Foundation

extension SizeChange {
    /// Smaller changes are noise.
    private static let threshold: Int64 = 1_000_000

    /// For example "+4.2 GB since Dec 18".
    var summary: String {
        let moment = Calendar.current.isDateInToday(since)
            ? since.formatted(.dateTime.hour().minute())
            : since.formatted(.dateTime.day().month(.abbreviated))
        guard abs(bytes) >= Self.threshold else { return String(localized: "no change since \(moment)") }
        return String(localized: "\(bytes.formattedDifference) since \(moment)")
    }
}
