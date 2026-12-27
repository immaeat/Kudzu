import Foundation
import Observation

/// UI state and user intents. Coordinates the services and holds their results;
/// file system work itself belongs in `Services`.
@MainActor @Observable
final class AppModel {
    private static let largeFilesLimit = 200

    /// The home folder as the system reports it.
    let home: String
    let favorites: Favorites
    let scanSession: ScanSession

    // MARK: Navigation state

    private(set) var sidebarItem: SidebarItem = .section(.overview)
    /// Scanned location the screens are about.
    private(set) var rootPath: String
    /// Folder shown on the map; nil until its location is scanned.
    var currentFolder: FileNode?

    // MARK: Scan results

    private var trees = ScannedTrees()
    /// Changes whenever a tree does. `FileNode` is not observable, so SwiftUI cannot see it being mutated in place;
    /// views that draw nodes use this as their `id` to be rebuilt.
    private(set) var treeRevision = 0
    /// Locations that did not exist during their last scan.
    private(set) var missing = Set<String>()
    /// Number of folders the last scan could not read.
    private(set) var deniedCount = 0
    private(set) var disk: DiskUsage
    private(set) var largeFiles: [FileNode] = []
    private var growthTracker: GrowthTracker

    // MARK: Cleanup state

    var cleanup = CleanupList()
    private(set) var isCleaning = false
    /// Summary of the last cleanup; shown as an alert until reset to nil.
    var report: String?

    init(home: String = NSHomeDirectory(), favorites: Favorites, snapshots: SnapshotStore = .standard) {
        self.home = home
        self.favorites = favorites
        scanSession = ScanSession(home: home)
        growthTracker = GrowthTracker(snapshots: snapshots)
        rootPath = favorites.paths.first ?? home
        disk = .read(for: home)
    }

    // MARK: Derived state

    var root: FileNode? {
        trees[rootPath]
    }

    var section: AppSection {
        if case let .section(section) = sidebarItem {
            section
        } else {
            .folders
        }
    }

    var isScanning: Bool {
        scanSession.isRunning
    }

    /// Scanning and cleaning both change the trees, so only one of them may run at a time.
    var isBusy: Bool {
        isScanning || isCleaning
    }

    var hasCleanupData: Bool {
        trees.cleanup != nil
    }

    /// Scanned locations that are not favorites.
    var otherLocations: [String] {
        trees.paths.filter { !favorites.contains($0) }
    }

    /// Last known size of a location; favorites remember it between launches.
    func size(of path: String) -> Int64? {
        trees[path]?.size ?? favorites.history(of: path)?.latest?.size
    }

    func title(of path: String) -> String {
        switch path {
        case home: String(localized: "Home folder")
        case DataVolume.path: String(localized: "Entire disk")
        default: path.lastPathComponent
        }
    }

    // MARK: Scanning

    /// Scans locations; see `AppModel+Scanning` for the ready-made variants.
    /// A cancelled scan keeps the previous results on screen.
    ///
    /// - Parameter target: Location to switch to once the scan completes.
    func scan(_ paths: [String], includingCleanup: Bool, showing target: String? = nil) {
        guard !isBusy else { return }
        let locations = paths.map { ScanSession.Location(path: $0, title: title(of: $0)) }
        scanSession.start(locations, includingCleanup: includingCleanup) { results in
            // A node's path is only valid while its tree is alive, so read it before replacing the trees.
            let openPath = self.currentFolder?.path
            self.store(results, for: paths)
            if let target {
                self.show(target)
            } else {
                self.restoreScreen(openPath: openPath, scanned: paths)
            }
        }
    }

    private func store(_ results: ScanSession.Results, for paths: [String]) {
        deniedCount = results.denied
        if let cleanupTree = results.cleanupTree {
            trees.cleanup = cleanupTree
        }
        for path in paths {
            let measurement = results.measurements[path]
            trees[path] = measurement?.tree
            if let measurement {
                missing.remove(path)
                favorites.record(measurement.tree.size, for: path)
                growthTracker.record(measurement.tree, at: path, denied: measurement.denied)
            } else {
                missing.insert(path)
            }
        }
        cleanup.selection = []
    }

    /// Stays in the same folder after a scan if it is still there.
    private func restoreScreen(openPath: String?, scanned paths: [String]) {
        if root == nil, let first = paths.first(where: { trees[$0] != nil }) {
            rootPath = first
        }
        if case .location = sidebarItem {
            sidebarItem = .location(rootPath)
        }
        currentFolder = openPath.flatMap { root?.find(path: $0) } ?? root
        refresh()
    }

    /// Recomputes everything derived from the trees. Call after every change to them.
    private func refresh() {
        disk = .read(for: root == nil ? home : rootPath)
        treeRevision += 1
        cleanup.update(CleanupCatalog.items(in: trees.all, home: home))
        largeFiles = Array((root?.files() ?? []).prefix(Self.largeFilesLimit))
        growthTracker.compare(root, at: rootPath)
    }

    // MARK: Growth

    /// Earlier snapshots the current location can be compared with, oldest first.
    var baselines: [Date] {
        growthTracker.baselines
    }

    /// What has grown in the current location; nil if there is nothing to compare with.
    var growth: FolderGrowth? {
        growthTracker.growth
    }

    /// Compares the current location with the snapshot taken at `date`.
    func compare(with date: Date) {
        growthTracker.compare(root, at: rootPath, since: date)
    }

    // MARK: Favorites

    func chooseFavorite() {
        guard let url = SystemActions.pickFolder(prompt: String(localized: "Add")) else { return }
        addFavorites([url])
    }

    /// Adds folders and measures the ones that have not been scanned yet. Anything but a folder is ignored.
    func addFavorites(_ urls: [URL]) {
        let added = urls.compactMap(FolderLocation.path(for:)).filter { favorites.add($0) }
        for path in added {
            if let size = trees[path]?.size {
                favorites.record(size, for: path)
            }
        }
        let unknown = added.filter { trees[$0] == nil }
        if !unknown.isEmpty {
            scan(unknown, includingCleanup: false)
        }
    }

    func removeFavorite(_ path: String) {
        favorites.remove(path)
        // An unscanned location has no row outside the favorites.
        guard trees[path] == nil else { return }
        if sidebarItem == .location(path) {
            sidebarItem = .section(.overview)
        }
        if rootPath == path {
            show(root: favorites.paths.first ?? home)
        }
    }

    // MARK: Navigation

    func show(_ section: AppSection) {
        sidebarItem = .section(section)
    }

    /// Selects a favorite or scanned location and opens its map.
    func show(_ location: String) {
        sidebarItem = .location(location)
        show(root: location)
    }

    private func show(root path: String) {
        rootPath = path
        currentFolder = root
        refresh()
    }

    /// Opens a folder on the map; files are shown in Finder instead.
    func explore(_ node: FileNode) {
        guard node.isDirectory else { return reveal([node]) }
        // Cleanup items may come from a tree other than the one on screen.
        if let target = root?.find(path: node.path) ?? trees.find(path: node.path) {
            let path = target.ancestors[0].path
            if path != rootPath {
                show(root: path)
            }
            currentFolder = target
            show(.folders)
        } else {
            // The cleanup tree is incomplete above this folder, so open the folder as a location of its own.
            let copy = node.copy()
            trees[copy.path] = copy
            show(copy.path)
        }
    }

    // MARK: Cleanup

    /// Cleans up the selected items.
    ///
    /// `mode` is a request: `CleanupItem.deletionMode(requested:)` has the final say for each item.
    func cleanSelected(mode: DeletionMode) {
        run(cleanup.selectedItems.compactMap { CleanupJob(item: $0, requestedMode: mode) })
    }

    func run(_ jobs: [CleanupJob]) {
        guard !isBusy, !jobs.isEmpty else { return }
        isCleaning = true
        Task {
            let sizes = trees.sizes
            let outcome = await CleanupService(home: home).run(jobs, in: trees.all)
            dropDeletedLocations()
            recordChangedSizes(since: sizes)
            leaveDeletedFolder()
            isCleaning = false
            refresh()
            report = outcome.summary
        }
    }

    private func recordChangedSizes(since oldSizes: [String: Int64]) {
        for path in trees.paths {
            guard let tree = trees[path], tree.size != oldSizes[path] else { continue }
            favorites.record(tree.size, for: path)
            growthTracker.recordAgain(tree, at: path)
        }
    }

    /// Forgets the trees whose own root folder was deleted.
    private func dropDeletedLocations() {
        for path in trees.paths where !FileManager.default.fileExists(atPath: path) {
            trees[path] = nil
            if favorites.contains(path) {
                missing.insert(path)
            }
            guard path == rootPath else { continue }
            rootPath = trees.paths.first ?? home
            if case .location = sidebarItem {
                sidebarItem = .section(.folders)
            }
        }
    }

    /// Moves the map up to the nearest folder that still exists.
    private func leaveDeletedFolder() {
        while let folder = currentFolder, folder !== root, root?.find(path: folder.path) !== folder {
            currentFolder = folder.parent ?? root
        }
    }
}
