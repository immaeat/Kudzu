import Foundation

/// The only place in the app that deletes files. Every object is checked against `DeletionPolicy` first.
struct Cleaner {
    let policy: DeletionPolicy

    func remove(_ path: String, mode: DeletionMode) throws {
        try policy.validate(path)
        let url = URL(fileURLWithPath: path)
        switch mode {
        case .trash: try FileManager.default.trashItem(at: url, resultingItemURL: nil)
        case .permanent: try FileManager.default.removeItem(at: url)
        }
    }

    /// Deletes everything inside the folder but keeps the folder itself.
    ///
    /// One failure does not stop the rest; returns a message for each object that could not be deleted.
    func removeContents(of path: String, mode: DeletionMode) -> [String] {
        let names: [String]
        do {
            names = try FileManager.default.contentsOfDirectory(atPath: path)
        } catch {
            return [Self.failureMessage(for: path, error)]
        }
        return names.compactMap { name in
            let child = path + "/" + name
            do {
                try remove(child, mode: mode)
                return nil
            } catch {
                return Self.failureMessage(for: child, error)
            }
        }
    }

    static func failureMessage(for path: String, _ error: Error) -> String {
        "\(path.lastPathComponent): \(error.localizedDescription)"
    }
}
