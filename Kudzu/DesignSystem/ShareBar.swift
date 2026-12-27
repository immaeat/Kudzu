import SwiftUI

/// Horizontal bar whose length is a fraction (0…1) of the available width.
struct ShareBar: View {
    let fraction: Double
    var color = Color.accentColor
    var height: CGFloat = 10

    var body: some View {
        GeometryReader { proxy in
            UnevenRoundedRectangle(bottomTrailingRadius: height * 0.4, topTrailingRadius: height * 0.4)
                .fill(color)
                .frame(width: max(2, proxy.size.width * min(1, fraction)))
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
