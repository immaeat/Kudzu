import CoreGraphics

/// Squarified treemap layout: tile areas are proportional to weights and shapes stay close to squares.
enum TreemapLayout {
    /// Returns one rectangle per weight, in the same order.
    ///
    /// Weights must be positive and sorted in descending order.
    static func rects(for weights: [Double], in bounds: CGRect) -> [CGRect] {
        let total = weights.reduce(0, +)
        guard total > 0, bounds.width > 0, bounds.height > 0 else { return weights.map { _ in .zero } }
        let scale = bounds.width * bounds.height / total
        let areas = weights.map { $0 * scale }
        var result: [CGRect] = []
        var free = bounds
        var start = 0
        // Each pass lays out one row along the shorter side of the remaining free space.
        while start < areas.count {
            let side = max(min(free.width, free.height), 0.0001)
            var end = start + 1
            var sum = areas[start]
            var worst = ratio(largest: areas[start], smallest: areas[start], sum: sum, side: side)
            // Extend the row for as long as that does not make its worst tile more elongated.
            while end < areas.count {
                let next = ratio(largest: areas[start], smallest: areas[end], sum: sum + areas[end], side: side)
                if next > worst {
                    break
                }
                worst = next
                sum += areas[end]
                end += 1
            }
            result += row(areas[start..<end], sum: sum, side: side, in: &free)
            start = end
        }
        return result
    }

    /// Lays out one row along the shorter side of `free` and cuts the space it takes off.
    private static func row(
        _ areas: ArraySlice<Double>,
        sum: Double,
        side: Double,
        in free: inout CGRect
    ) -> [CGRect] {
        let thickness = sum / side
        let isVertical = free.width >= free.height
        var offset = 0.0
        var result: [CGRect] = []
        for area in areas {
            let length = area / max(thickness, 0.0001)
            result.append(
                isVertical
                    ? CGRect(x: free.minX, y: free.minY + offset, width: thickness, height: length)
                    : CGRect(x: free.minX + offset, y: free.minY, width: length, height: thickness)
            )
            offset += length
        }
        if isVertical {
            free.origin.x += thickness
            free.size.width = max(0, free.width - thickness)
        } else {
            free.origin.y += thickness
            free.size.height = max(0, free.height - thickness)
        }
        return result
    }

    /// Worst aspect ratio in a row with the given total area; 1 is a perfect square.
    private static func ratio(largest: Double, smallest: Double, sum: Double, side: Double) -> Double {
        let sum2 = sum * sum
        let side2 = side * side
        return max(side2 * largest / sum2, sum2 / (side2 * smallest))
    }
}
