import SwiftUI

/// Size range that gives an object its color on the folder map.
/// The limits are absolute, so a color means the same in every folder; the share of a folder is shown by tile area.
enum SizeClass: Int, CaseIterable {
    case tiny, small, medium, large, huge

    init(size: Int64) {
        switch size {
        case ..<100_000_000: self = .tiny
        case ..<1_000_000_000: self = .small
        case ..<5_000_000_000: self = .medium
        case ..<20_000_000_000: self = .large
        default: self = .huge
        }
    }

    var title: String {
        switch self {
        case .tiny: String(localized: "under 100 MB")
        case .small: String(localized: "100 MB – 1 GB")
        case .medium: String(localized: "1–5 GB")
        case .large: String(localized: "5–20 GB")
        case .huge: String(localized: "20 GB and up")
        }
    }

    var color: Color {
        Theme.sizes[rawValue]
    }

    /// Text color readable on top of `color`.
    var labelColor: Color {
        self == .huge ? .white : .black
    }
}
