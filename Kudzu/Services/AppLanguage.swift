import Foundation

/// Language of the interface.
///
/// The choice is stored where macOS itself keeps the language of an app, so it also covers the standard menus and
/// panels and stays in sync with System Settings → Language & Region → Applications. macOS reads it at launch only.
///
/// To support another language, add a case here and its translations to the string catalogs.
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case russian = "ru"

    private static let key = "AppleLanguages"

    var id: Self {
        self
    }

    /// Name of the language in that language, so that it can be found whatever the current one is.
    var title: String {
        switch self {
        case .english: "English"
        case .russian: "Русский"
        }
    }

    /// The language the running app was launched with.
    static var current: AppLanguage {
        Bundle.main.preferredLocalizations.first.flatMap(AppLanguage.init(identifier:)) ?? .english
    }

    /// The language chosen for the app, or nil if there was no choice yet.
    ///
    /// - Parameter domain: Name of the app's own defaults. The language of the system must not be taken for a choice.
    static func saved(
        in defaults: UserDefaults = .standard,
        domain: String? = Bundle.main.bundleIdentifier
    ) -> AppLanguage? {
        let languages = domain.flatMap { defaults.persistentDomain(forName: $0) }?[key] as? [String]
        return languages?.lazy.compactMap(AppLanguage.init(identifier:)).first
    }

    func save(in defaults: UserDefaults = .standard) {
        defaults.set([rawValue], forKey: Self.key)
    }

    /// Makes the app start in English regardless of the system language until the user chooses another one.
    /// Call before anything is localized.
    static func applyDefault() {
        if saved() == nil {
            AppLanguage.english.save()
        }
    }

    /// Accepts identifiers with a region, such as "ru-US".
    private init?(identifier: String) {
        guard let code = Locale(identifier: identifier).language.languageCode?.identifier else { return nil }
        self.init(rawValue: code)
    }
}
