import Foundation
import Observation

/// Folders the user keeps an eye on, with the history of their sizes. Persisted between launches.
@MainActor @Observable
final class Favorites {
    private static let pathsKey = "favoritePaths"
    private static let historiesKey = "favoriteHistories"

    /// Absolute paths in the user's order.
    private(set) var paths: [String]
    /// Kept after a folder is removed from favorites, so adding it back does not lose the history.
    private var histories: [String: SizeHistory]
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        paths = defaults.stringArray(forKey: Self.pathsKey) ?? []
        histories = defaults.data(forKey: Self.historiesKey)
            .flatMap { try? JSONDecoder().decode([String: SizeHistory].self, from: $0) } ?? [:]
    }

    func contains(_ path: String) -> Bool {
        paths.contains(path)
    }

    func history(of path: String) -> SizeHistory? {
        histories[path]
    }

    /// Returns false if the folder is already in the list.
    @discardableResult
    func add(_ path: String) -> Bool {
        guard !contains(path) else { return false }
        paths.append(path)
        savePaths()
        return true
    }

    func remove(_ path: String) {
        paths.removeAll { $0 == path }
        savePaths()
    }

    func move(from source: IndexSet, to destination: Int) {
        let moved = source.map { paths[$0] }
        let index = destination - source.filter { $0 < destination }.count
        paths.removeAll { moved.contains($0) }
        paths.insert(contentsOf: moved, at: index)
        savePaths()
    }

    /// Ignores folders that are not favorites.
    func record(_ size: Int64, for path: String, at date: Date = .now) {
        guard contains(path) else { return }
        histories[path, default: SizeHistory()].record(size, at: date)
        if let data = try? JSONEncoder().encode(histories) {
            defaults.set(data, forKey: Self.historiesKey)
        }
    }

    private func savePaths() {
        defaults.set(paths, forKey: Self.pathsKey)
    }
}
