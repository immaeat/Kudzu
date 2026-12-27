import XCTest
@testable import Kudzu

final class GrowthTests: XCTestCase {
    private let mb: Int64 = 1_000_000
    private let start = Date(timeIntervalSince1970: 1_700_000_000.1234)

    private func folder(_ name: String, _ megabytes: Int64, _ children: [FileNode] = []) -> FileNode {
        let node = FileNode(name: name, isDirectory: true, size: megabytes * mb)
        children.forEach(node.add)
        return node
    }

    /// Nodes refer to their parents weakly, so the trees must outlive the checks.
    private var trees: [FileNode] = []

    private func growth(from old: FileNode, to new: FileNode) -> FolderGrowth {
        trees += [old, new]
        return FolderGrowth(of: new, denied: 0, since: start, snapshot: FolderSnapshot(of: old, denied: 0))
    }

    func testReportsDeepestFolderOnce() {
        let old = folder("/r", 300, [folder("a", 200, [folder("b", 100)]), folder("c", 50)])
        let new = folder("/r", 800, [folder("a", 700, [folder("b", 600)]), folder("c", 55)])
        let result = growth(from: old, to: new)
        XCTAssertEqual(result.total, 500 * mb)
        XCTAssertEqual(result.folders.map(\.node.path), ["/r/a/b"])
        XCTAssertEqual(result.folders.map(\.growth), [500 * mb])
    }

    func testGrowthIsFoundInsideShrunkFolder() {
        let old = folder("/r", 1000, [folder("a", 1000, [folder("b", 100), folder("c", 900)])])
        let new = folder("/r", 300, [folder("a", 300, [folder("b", 300)])])
        let result = growth(from: old, to: new)
        XCTAssertEqual(result.total, -700 * mb)
        XCTAssertEqual(result.folders.map(\.node.path), ["/r/a/b"])
    }

    func testNewFolderIsNotSplit() {
        let result = growth(
            from: folder("/r", 100),
            to: folder("/r", 600, [folder("new", 500, [folder("x", 250), folder("y", 250)])])
        )
        XCTAssertEqual(result.folders.map(\.node.path), ["/r/new"])
        XCTAssertNil(result.folders.first?.oldSize)
    }

    func testScatteredGrowthIsReportedByParent() {
        let old = folder("/r", 100, [folder("a", 100, [folder("b", 20)])])
        let new = folder("/r", 400, [folder("a", 400, [folder("b", 45)])])
        XCTAssertEqual(growth(from: old, to: new).folders.map(\.node.path), ["/r/a"])
    }
}
