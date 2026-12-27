import XCTest
@testable import Kudzu

final class AppLanguageTests: XCTestCase {
    func testSavedLanguage() throws {
        let suite = "kudzu-test-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        XCTAssertNil(AppLanguage.saved(in: defaults, domain: suite), "the system language is not a choice")
        AppLanguage.russian.save(in: defaults)
        XCTAssertEqual(AppLanguage.saved(in: defaults, domain: suite), .russian)
        // System Settings adds a region.
        defaults.set(["fr-FR", "en-US"], forKey: "AppleLanguages")
        XCTAssertEqual(AppLanguage.saved(in: defaults, domain: suite), .english)
    }

    func testEveryLanguageIsBundled() {
        for language in AppLanguage.allCases {
            XCTAssertTrue(Bundle.main.localizations.contains(language.rawValue), language.title)
        }
    }
}
