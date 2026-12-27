import XCTest
@testable import Kudzu

final class FileNodeTests: XCTestCase {
    func testReplaceUpdatesAncestors() {
        let root = FileNode(name: "/r", isDirectory: true, size: 100)
        let a = FileNode(name: "a", isDirectory: true, size: 80)
        let b = FileNode(name: "b", isDirectory: true, size: 50)
        root.add(a)
        a.add(b)
        b.replace(with: FileNode(name: "/r/a/b", isDirectory: true, size: 10))
        XCTAssertEqual([root.size, a.size, b.size], [60, 40, 10])
        b.replace(with: nil)
        XCTAssertEqual([root.size, a.size], [50, 30])
        XCTAssertNil(root.find(path: "/r/a/b"))
    }
}
