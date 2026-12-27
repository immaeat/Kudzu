import XCTest
@testable import Kudzu

final class FavoritesTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    func testChangeIsMeasuredOverAWeek() {
        var history = SizeHistory()
        XCTAssertNil(history.change)
        history.record(100, at: start, calendar: .utc)
        XCTAssertNil(history.change, "one measurement is not enough to compare")
        history.record(130, at: start + 2 * .day, calendar: .utc)
        XCTAssertEqual(history.change, SizeChange(bytes: 30, since: start))
        history.record(90, at: start + 9 * .day, calendar: .utc)
        XCTAssertEqual(history.change, SizeChange(bytes: -40, since: start + 2 * .day))
    }

    func testPastDaysKeepOnlyLastMeasurement() {
        var history = SizeHistory()
        for (offset, size) in [(0.0, 1), (60, 2), (120, 3), (.day, 4), (.day + 60, 5)] as [(TimeInterval, Int64)] {
            history.record(size, at: start + offset, calendar: .utc)
        }
        XCTAssertEqual(history.snapshots.map(\.size), [3, 4, 5])
    }

    @MainActor
    func testFavoritesPersist() throws {
        let suite = "kudzu-test-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let favorites = Favorites(defaults: defaults)
        for path in ["/a", "/b", "/c"] {
            XCTAssertTrue(favorites.add(path))
        }
        XCTAssertFalse(favorites.add("/a"))
        favorites.record(10, for: "/a")
        favorites.record(10, for: "/other")
        favorites.move(from: IndexSet(integer: 0), to: 3)
        favorites.remove("/b")

        let restored = Favorites(defaults: defaults)
        XCTAssertEqual(restored.paths, ["/c", "/a"])
        XCTAssertEqual(restored.history(of: "/a")?.latest?.size, 10)
        XCTAssertNil(restored.history(of: "/other"))
    }
}
