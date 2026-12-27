import XCTest
@testable import Kudzu

final class TreemapTests: XCTestCase {
    func testTreemapFillsBounds() {
        let bounds = CGRect(x: 0, y: 0, width: 600, height: 400)
        let weights: [Double] = [50, 20, 10, 10, 5, 3, 1, 1]
        let rects = TreemapLayout.rects(for: weights, in: bounds)
        XCTAssertEqual(rects.count, weights.count)
        for (rect, weight) in zip(rects, weights) {
            XCTAssertEqual(rect.width * rect.height, 2400 * weight, accuracy: 0.5)
            XCTAssertTrue(bounds.insetBy(dx: -0.01, dy: -0.01).contains(rect))
        }
    }

    func testSizeClassLimits() {
        let expected: [(Int64, SizeClass)] = [
            (0, .tiny), (99_999_999, .tiny), (100_000_000, .small), (1_000_000_000, .medium),
            (5_000_000_000, .large), (19_999_999_999, .large), (20_000_000_000, .huge),
        ]
        for (size, sizeClass) in expected {
            XCTAssertEqual(SizeClass(size: size), sizeClass, "\(size)")
        }
        XCTAssertEqual(Theme.sizes.count, SizeClass.allCases.count)
    }
}
