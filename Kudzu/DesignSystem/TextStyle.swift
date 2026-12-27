import SwiftUI

extension View {
    /// Single line that loses its middle when space runs out: both ends of a file name or path matter.
    func middleTruncated() -> some View {
        lineLimit(1).truncationMode(.middle)
    }
}

extension Text {
    /// Small gray text under or next to the main one.
    ///
    /// Styles the text itself rather than the view: a view style is dimmed once more inside disabled controls,
    /// which makes the text unreadable.
    func secondaryCaption() -> Text {
        font(.caption).foregroundStyle(.secondary)
    }
}
