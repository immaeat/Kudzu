import XCTest
@testable import Kudzu

final class CleanupListTests: XCTestCase {
    private func item(_ path: String, _ group: CleanupGroup, size: Int64) -> CleanupItem {
        CleanupItem(node: FileNode(name: path, isDirectory: true, size: size), title: path, group: group)
    }

    func testOnlySafeItemsAreSelectedInBulk() {
        var list = CleanupList()
        list.update([
            item("/trash", .trash, size: 1),
            item("/cache", .caches, size: 2),
            item("/model", .review, size: 4),
        ])
        list.selectSafe()
        XCTAssertEqual(list.selectedItems.map(\.id), ["/cache"])
        XCTAssertEqual(list.safeSize, 2)
    }

    func testUpdateDeselectsMissingItems() {
        var list = CleanupList()
        list.update([item("/a", .caches, size: 1), item("/b", .caches, size: 1)])
        list.selection = ["/a", "/b"]
        list.update([item("/b", .caches, size: 1)])
        XCTAssertEqual(list.selection, ["/b"])
    }
}
