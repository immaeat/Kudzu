import XCTest
@testable import Kudzu

final class DiskScannerTests: TemporaryHomeTestCase {
    /// Reference size according to the system `du` utility.
    private func du(_ path: String) throws -> Int64 {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/du")
        process.arguments = ["-xsk", path]
        process.standardOutput = pipe
        try process.run()
        let text = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        let kilobytes = try XCTUnwrap(text.split(separator: "\t").first.flatMap { Int64($0) })
        return kilobytes * 1024
    }

    func testScannerMatchesDu() async throws {
        try write("top.bin", megabytes: 12)
        try write("a/b/c/d/e/deep.bin", megabytes: 15)
        try write("a/b/c/d/small.txt")
        try write("a/b/medium.bin", megabytes: 3)
        try write("x/tiny.txt")
        try FileManager.default.linkItem(atPath: home + "/top.bin", toPath: home + "/a/b/c/d/hard.bin")
        try FileManager.default.createSymbolicLink(atPath: home + "/x/loop", withDestinationPath: home)

        let root = try await scan()
        XCTAssertEqual(root.size, try du(home))
        XCTAssertEqual(root.find(path: home + "/a/b/c/d/e")?.size, try du(home + "/a/b/c/d/e"))
        XCTAssertNotNil(root.find(path: home + "/a/b/c/d/e/deep.bin"))
        XCTAssertNil(root.find(path: home + "/x"), "small folders must not get a node")
        XCTAssertGreaterThan(root.remainder, 0)
    }
}
