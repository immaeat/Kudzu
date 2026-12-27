import XCTest
@testable import Kudzu

/// The tests check the decisions about what may be deleted, but never delete anything themselves.
final class DeletionPolicyTests: TemporaryHomeTestCase {
    func testValidationRefusesDangerousPaths() throws {
        let policy = DeletionPolicy(home: home)
        try write("Documents/a.txt")
        try write("Library/Caches/Foo/a.txt")
        try write(".ssh/id")
        try FileManager.default.createSymbolicLink(atPath: home + "/link", withDestinationPath: "/usr")

        assertRefused(
            [
                (home, .outsideHome),
                ("/", .outsideHome),
                ("/usr/bin", .outsideHome),
                (home + "-other/x", .outsideHome),
                (home + "/Documents/../../x", .outsideHome),
                (home + "/Documents", .protected),
                (home + "/Library", .protected),
                (home + "/Library/Caches", .protected),
                (home + "/.ssh/id", .protected),
                (home + "/link/bin", .symlink),
                (home + "/Library/Containers/com.docker.docker/Data/Docker.raw", .protected),
            ],
            by: policy
        )
        XCTAssertNoThrow(try policy.validate(home + "/Library/Caches/Foo"))
        XCTAssertNoThrow(try policy.validate(home + "/Documents/a.txt"))
    }

    /// Deleting a folder deletes everything inside, so a folder that contains protected data is protected as well.
    func testParentsOfProtectedTreesAreRefused() throws {
        let policy = DeletionPolicy(home: home)
        try write("Library/Application Support/MobileSync/Backup/a.txt")
        try write("Library/Application Support/MobileSyncOther/a.txt")
        try write("Library/Developer/CoreSimulator/Devices/a.txt")
        try write("Library/Developer/CoreSimulator/Caches/a.txt")

        assertRefused(
            [
                (home + "/Library/Application Support/MobileSync", .protected),
                (home + "/Library/Application Support/MobileSync/Backup", .protected),
                (home + "/Library/Developer/CoreSimulator", .protected),
                (home + "/Library/Developer/CoreSimulator/Devices", .protected),
            ],
            by: policy
        )
        XCTAssertNoThrow(try policy.validate(home + "/Library/Application Support/MobileSyncOther"))
        XCTAssertNoThrow(try policy.validate(home + "/Library/Developer/CoreSimulator/Caches"))
    }

    /// Scanning "/" yields paths on the Data volume; the home folder must still be recognized and protected there.
    func testHomeIsRecognizedOnDataVolume() async throws {
        try write("Library/Caches/Foo/x.bin", megabytes: 2)
        try write("Documents/a.txt")
        try write(".ssh/id")
        try FileManager.default.createSymbolicLink(atPath: home + "/link", withDestinationPath: "/usr")

        let alias = DataVolume.home(home, inTreeAt: DataVolume.path)
        XCTAssertEqual(alias, DataVolume.path + home)
        XCTAssertEqual(DataVolume.home(home, inTreeAt: home), home)
        XCTAssertEqual(DataVolume.home("/no/such/home", inTreeAt: DataVolume.path), "/no/such/home")

        let scanned = await DiskScanner(path: alias).scan()
        let items = try CleanupCatalog.items(in: [XCTUnwrap(scanned)], home: home)
        XCTAssertEqual(items.map(\.id), [alias + "/Library/Caches/Foo"])

        let policy = DeletionPolicy(home: alias)
        XCTAssertNoThrow(try policy.validate(alias + "/Library/Caches/Foo"))
        assertRefused(
            [
                (alias, .outsideHome),
                (DataVolume.path + "/Users", .outsideHome),
                (alias + "/Documents", .protected),
                (alias + "/Library/Caches", .protected),
                (alias + "/.ssh/id", .protected),
                (alias + "/link/bin", .symlink),
            ],
            by: policy
        )
    }
}
