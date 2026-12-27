import XCTest
@testable import Kudzu

final class SnapshotStoreTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_700_000_000.1234)

    func testSnapshotThinning() {
        let dates = [0, 60, .day, .day + 60, .day + 120].map { start + $0 }
        XCTAssertEqual(SnapshotStore.kept(dates, now: dates[4], calendar: .utc), [dates[1], dates[2], dates[4]])
    }

    func testDefaultBaselineIsAWeekAgo() {
        let dates = [0, 2 * .day, 5 * .day].map { start + $0 }
        XCTAssertNil(SnapshotStore.defaultBaseline(among: [], for: start))
        XCTAssertEqual(SnapshotStore.defaultBaseline(among: dates, for: start + 6 * .day), dates[0])
        XCTAssertEqual(SnapshotStore.defaultBaseline(among: dates, for: start + 10 * .day), dates[1])
    }

    func testStoreRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: "kudzu-test-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = SnapshotStore(directory: directory)
        XCTAssertEqual(store.dates(for: "/a"), [])
        let snapshot = FolderSnapshot(sizes: ["": 5, "x/y": 3], denied: 2)
        let date = try store.record(snapshot, for: "/a", at: start, calendar: .utc)
        XCTAssertEqual(store.dates(for: "/a"), [date])
        XCTAssertEqual(store.snapshot(for: "/a", at: date), snapshot)
        XCTAssertEqual(store.dates(for: "/b"), [])
    }
}
