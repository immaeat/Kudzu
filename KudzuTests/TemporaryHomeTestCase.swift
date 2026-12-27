import XCTest
@testable import Kudzu

/// Base for tests that need real files: gives each test an empty folder to use as the home folder.
class TemporaryHomeTestCase: XCTestCase {
    private(set) var home = ""

    override func setUpWithError() throws {
        let base = try XCTUnwrap(NSTemporaryDirectory().realPath)
        home = base + "/kudzu-test-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: home, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(atPath: home)
    }

    /// Creates a file with intermediate folders, relative to the temporary home.
    func write(_ path: String, megabytes: Int = 0) throws {
        let url = URL(fileURLWithPath: home + "/" + path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(repeating: 7, count: max(1, megabytes * 1_048_576)).write(to: url)
    }

    /// Scans a path relative to the temporary home, or the whole home if it is empty.
    ///
    /// Runs on the caller's actor, so that main actor tests can use it as well.
    nonisolated(nonsending) func scan(_ path: String = "") async throws -> FileNode {
        let node = await DiskScanner(path: path.isEmpty ? home : home + "/" + path).scan()
        return try XCTUnwrap(node)
    }

    func assertRefused(
        _ refused: [(path: String, reason: DeletionPolicy.Refusal)],
        by policy: DeletionPolicy,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        for (path, reason) in refused {
            XCTAssertThrowsError(try policy.validate(path), path, file: file, line: line) {
                XCTAssertEqual($0 as? DeletionPolicy.Refusal, reason, path, file: file, line: line)
            }
        }
    }
}
