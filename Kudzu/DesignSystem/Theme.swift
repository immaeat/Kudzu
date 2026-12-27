import SwiftUI

extension Color {
    /// Creates a color from 0xRRGGBB values that follows the system appearance.
    init(light: UInt32, dark: UInt32) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            let hex = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(
                srgbRed: CGFloat(hex >> 16 & 0xFF) / 255,
                green: CGFloat(hex >> 8 & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

/// Colors of the charts. Everything else uses system colors and the user's accent color.
enum Theme {
    /// Chart colors. The order keeps neighbours distinguishable for color-blind users.
    static let series: [Color] = [
        Color(light: 0x257DE0, dark: 0x338CED),
        Color(light: 0xF47230, dark: 0xE76624),
        Color(light: 0x00B894, dark: 0x00A888),
        Color(light: 0xF2A600, dark: 0xD28E05),
        Color(light: 0xEE7FAC, dark: 0xE24D8B),
    ]
    static let folder = series[0]
    /// Scale for `SizeClass`, from green for the smallest to red for the largest.
    static let sizes: [Color] = [
        Color(light: 0x23914A, dark: 0x2A9850),
        Color(light: 0x93C83E, dark: 0x93C83E),
        Color(light: 0xFFDC4A, dark: 0xFFDC4A),
        Color(light: 0xF28A1E, dark: 0xF28A1E),
        Color(light: 0xC92323, dark: 0xD63A35),
    ]
    static let other = Color(light: 0xC2C2C2, dark: 0x5A5A5A)
    /// Unused part of a chart.
    static let track = Color(nsColor: .quaternaryLabelColor)
}
