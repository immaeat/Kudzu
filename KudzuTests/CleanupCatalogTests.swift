import XCTest
@testable import Kudzu

final class CleanupCatalogTests: TemporaryHomeTestCase {
    func testCatalogOnlyOffersRestorableFolders() async throws {
        try write("dev/app/package.json")
        try write("dev/app/node_modules/x.bin", megabytes: 2)
        try write("dev/orphan/node_modules/x.bin", megabytes: 2)
        try write(".tool/ext/package.json")
        try write(".tool/ext/node_modules/x.bin", megabytes: 2)
        try write("Library/Caches/Foo/x.bin", megabytes: 2)
        try write("Library/Caches/com.apple.Foo/x.bin", megabytes: 2)
        try write(".cache/pip/x.bin", megabytes: 2)
        try write(".cache/unknown/x.bin", megabytes: 2)
        // Nodes refer to their parents weakly, so the tree must outlive the checks.
        let root = try await scan()
        let items = CleanupCatalog.items(in: [root], home: home)
        let groups = Dictionary(uniqueKeysWithValues: items.map { (String($0.id.dropFirst(home.count + 1)), $0.group) })
        XCTAssertEqual(groups, [
            "dev/app/node_modules": .developer, "Library/Caches/Foo": .caches,
            ".cache/pip": .developer, ".cache/unknown": .review,
        ])
    }
}
