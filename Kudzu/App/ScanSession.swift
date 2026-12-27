import Foundation
import Observation

/// Runs scans one at a time and publishes the progress of the current one.
@MainActor @Observable
final class ScanSession {
    struct Location {
        let path: String
        /// Shown while the location is being scanned.
        let title: String
    }

    struct Measurement {
        let tree: FileNode
        /// Number of folders that could not be read.
        let denied: Int
    }

    struct Results {
        /// Measured locations by path; the ones that do not exist are absent.
        fileprivate(set) var measurements: [String: Measurement] = [:]
        /// Tree to look for removable data in; nil if the scan did not cover it.
        fileprivate(set) var cleanupTree: FileNode?
        /// Number of folders that could not be read in the whole scan.
        fileprivate(set) var denied = 0
    }

    private static let progressInterval = Duration.milliseconds(150)

    private(set) var isRunning = false
    private(set) var progress = DiskScanner.Progress()
    /// What is being scanned right now.
    private(set) var title = ""

    @ObservationIgnored private let home: String
    /// The scanner at work, kept so that it can be cancelled.
    @ObservationIgnored private var scanner: DiskScanner?
    @ObservationIgnored private var isCancelled = false
    /// Total progress of the completed steps.
    @ObservationIgnored private var finished = DiskScanner.Progress()

    init(home: String) {
        self.home = home
    }

    /// Does nothing if a scan is already running.
    ///
    /// - Parameter completion: Not called if the scan is cancelled.
    func start(
        _ locations: [Location],
        includingCleanup: Bool,
        completion: @escaping @MainActor (Results) -> Void
    ) {
        guard !isRunning else { return }
        isRunning = true
        isCancelled = false
        progress = .init()
        finished = .init()
        Task {
            let results = await run(locations, includingCleanup: includingCleanup)
            isRunning = false
            if !isCancelled {
                completion(results)
            }
        }
    }

    func cancel() {
        isCancelled = true
        scanner?.cancel()
    }

    private func run(_ locations: [Location], includingCleanup: Bool) async -> Results {
        var results = Results()
        for (index, location) in locations.enumerated() {
            let count = locations.count > 1 ? String(localized: " (\(index + 1) of \(locations.count))") : ""
            results.measurements[location.path] = await measure(location.path, title: location.title + count)
        }
        // A scan of the whole home folder already covers everything.
        results.cleanupTree = results.measurements.values.map(\.tree).first(where: containsHome)
        if results.cleanupTree == nil, includingCleanup {
            results.cleanupTree = await measureCleanupLocations()
        }
        results.denied = finished.denied
        return results
    }

    private func measureCleanupLocations() async -> FileNode {
        let title = String(localized: "Looking for data to clean up")
        var scanned: [FileNode] = []
        for path in CleanupLocations.paths {
            if let measurement = await measure(home + "/" + path, title: title) {
                scanned.append(measurement.tree)
            }
        }
        return CleanupLocations.tree(home: home, scanned: scanned)
    }

    /// Scans one path, showing progress on top of what the previous steps have finished.
    private func measure(_ path: String, title: String) async -> Measurement? {
        guard !isCancelled else { return nil }
        let scanner = DiskScanner(path: path)
        self.scanner = scanner
        self.title = title
        let base = finished
        // Poll instead of receiving callbacks: the scanner processes far more files than the UI can redraw.
        let polling = Task {
            while !Task.isCancelled {
                progress = base.adding(scanner.progress)
                try? await Task.sleep(for: Self.progressInterval)
            }
        }
        let tree = await scanner.scan()
        polling.cancel()
        self.scanner = nil
        let result = scanner.progress
        finished = base.adding(result)
        return tree.map { Measurement(tree: $0, denied: result.denied) }
    }

    private func containsHome(_ tree: FileNode) -> Bool {
        tree.find(path: DataVolume.home(home, inTreeAt: tree.path)) != nil
    }
}

private extension DiskScanner.Progress {
    func adding(_ other: Self) -> Self {
        Self(
            items: items + other.items,
            bytes: bytes + other.bytes,
            denied: denied + other.denied,
            currentPath: other.currentPath
        )
    }
}
