import XCTest
@testable import Kudzu

final class CleanupItemTests: XCTestCase {
    func testDeletionModeRespectsItem() {
        let node = FileNode(name: "/home/x", isDirectory: true, size: 1)
        for requested in [DeletionMode.trash, .permanent] {
            func mode(_ group: CleanupGroup, valuable: Bool = false) -> DeletionMode {
                CleanupItem(node: node, title: "", group: group, isValuable: valuable)
                    .deletionMode(requested: requested)
            }
            XCTAssertEqual(mode(.trash), .permanent)
            XCTAssertEqual(mode(.review), .trash)
            XCTAssertEqual(mode(.developer, valuable: true), .trash)
            XCTAssertEqual(mode(.caches), requested)
            XCTAssertEqual(mode(.developer), requested)
        }
        XCTAssertFalse(CleanupItem(node: node, title: "", group: .developer, isValuable: true).isSafe)
        XCTAssertFalse(CleanupItem(node: node, title: "", group: .developer, manualOnly: true).isSafe)
        XCTAssertFalse(CleanupItem(node: node, title: "", group: .trash).isSafe)
        XCTAssertTrue(CleanupItem(node: node, title: "", group: .developer).isSafe)
    }

    func testManualOnlyItemsProduceNoJob() {
        let node = FileNode(name: "/home/Downloads", isDirectory: true, size: 1)
        let manual = CleanupItem(node: node, title: "", group: .review, manualOnly: true)
        XCTAssertNil(CleanupJob(item: manual, requestedMode: .trash))
        let regular = CleanupItem(node: node, title: "", group: .caches)
        XCTAssertNotNil(CleanupJob(item: regular, requestedMode: .trash))
    }

    @MainActor
    func testTrashIsEmptiedFirst() {
        let jobs = ["/a", "/.Trash", "/b"].map {
            CleanupJob(node: FileNode(name: "/home" + $0, isDirectory: true), mode: .permanent)
        }
        XCTAssertEqual(
            CleanupService.ordered(jobs, home: "/home").map(\.path),
            ["/.Trash", "/a", "/b"].map { "/home" + $0 }
        )
    }
}
