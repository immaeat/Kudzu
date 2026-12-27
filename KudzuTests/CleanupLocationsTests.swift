import XCTest
@testable import Kudzu

/// Cleanup must work without a scan of the whole home folder. Nothing is deleted here except test data.
final class CleanupLocationsTests: TemporaryHomeTestCase {
    func testLocationsDoNotOverlap() {
        let paths = CleanupLocations.paths
        XCTAssertTrue(paths.contains(".cache"))
        XCTAssertFalse(paths.contains(".cache/huggingface"))
        for path in paths {
            XCTAssertFalse(paths.contains { path.hasPrefix($0 + "/") }, path)
        }
    }

    func testPartialTreeGivesSameItemsAsFullScan() async throws {
        try write("Library/Caches/Foo/x.bin", megabytes: 2)
        try write(".cache/huggingface/x.bin", megabytes: 2)
        try write("Downloads/x.bin", megabytes: 2)
        let partial = try await CleanupLocations.tree(home: home, scanned: [
            scan("Library/Caches"),
            scan(".cache"),
            scan("Downloads"),
        ])
        let full = try await scan()
        let expected = CleanupCatalog.items(in: [full], home: home)
        let actual = CleanupCatalog.items(in: [partial], home: home)
        XCTAssertEqual(Set(actual.map(\.id)), Set(expected.map(\.id)))
        XCTAssertEqual(actual.totalSize, expected.totalSize)
        XCTAssertEqual(actual.count, 3)
        XCTAssertEqual(
            CleanupCatalog.items(in: [partial, full], home: home).count,
            3,
            "no duplicates from overlapping trees"
        )
    }

    func testFoldersInsideLibraryAreNotProjects() async throws {
        try write("Library/Tool/package.json")
        try write("Library/Tool/node_modules/x.bin", megabytes: 2)
        let tree = try await scan("Library/Tool")
        XCTAssertTrue(CleanupCatalog.items(in: [tree], home: home).isEmpty)
    }

    @MainActor
    func testCleaningUpdatesOverlappingTrees() async throws {
        try write("Library/Caches/Foo/x.bin", megabytes: 2)
        try write("Library/Caches/Bar/x.bin", megabytes: 2)
        let caches = try await scan("Library/Caches")
        let partial = CleanupLocations.tree(home: home, scanned: [caches])
        let node = try XCTUnwrap(partial.find(path: home + "/Library/Caches/Foo"))
        let outcome = await CleanupService(home: home).run(
            [CleanupJob(node: node, mode: .permanent)],
            in: [partial, caches]
        )
        XCTAssertEqual(outcome.failures, [])
        for tree in [partial, caches] {
            XCTAssertNil(tree.find(path: home + "/Library/Caches/Foo"))
            XCTAssertNotNil(tree.find(path: home + "/Library/Caches/Bar"))
        }
        XCTAssertEqual(partial.find(path: home + "/Library/Caches")?.size, caches.size)
    }
}
