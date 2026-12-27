import XCTest
@testable import Kudzu

final class ScannedTreesTests: XCTestCase {
    func testCleanupTreeIsNotRepeated() {
        let home = FileNode(name: "/home", isDirectory: true)
        let other = FileNode(name: "/other", isDirectory: true)
        var trees = ScannedTrees()
        trees["/home"] = home
        trees["/other"] = other
        trees.cleanup = home
        XCTAssertEqual(trees.all, [home, other])

        let partial = FileNode(name: "/home", isDirectory: true)
        trees.cleanup = partial
        XCTAssertEqual(trees.all, [partial, home, other])
    }

    func testFindLooksInEveryLocation() {
        let root = FileNode(name: "/b", isDirectory: true)
        let child = FileNode(name: "x", isDirectory: true)
        root.add(child)
        var trees = ScannedTrees()
        trees["/a"] = FileNode(name: "/a", isDirectory: true)
        trees["/b"] = root
        XCTAssertEqual(trees.find(path: "/b/x"), child)
        XCTAssertNil(trees.find(path: "/a/x"))
    }
}
