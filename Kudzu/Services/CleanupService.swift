import Foundation

/// What a cleanup actually achieved, measured on disk.
struct CleanupOutcome {
    var deletedBytes: Int64 = 0
    var trashedBytes: Int64 = 0
    var failures: [String] = []
}

/// Runs deletion jobs and keeps the scanned trees in sync with the disk.
///
/// Files are deleted and re-measured in the background; the trees are only mutated on the main actor.
@MainActor
struct CleanupService {
    /// The home folder as the system reports it; a job's path may spell it differently, see `DataVolume`.
    let home: String

    /// `trees` may overlap: the result of a job is applied to each tree that contains the object.
    func run(_ jobs: [CleanupJob], in trees: [FileNode]) async -> CleanupOutcome {
        var outcome = CleanupOutcome()
        for job in Self.ordered(jobs, home: home) {
            let sizeBefore = job.node.size
            let (failures, fresh) = await perform(job)
            outcome.failures += failures
            job.node.replace(with: fresh?.copy())
            for twin in Self.nodes(at: job.path, in: trees) where twin !== job.node {
                twin.replace(with: fresh?.copy())
            }

            let removed = max(0, sizeBefore - (fresh?.size ?? 0))
            switch job.mode {
            case .trash: outcome.trashedBytes += removed
            case .permanent: outcome.deletedBytes += removed
            }
        }
        if outcome.trashedBytes > 0 {
            await remeasureTrash(in: trees)
        }
        return outcome
    }

    /// Puts emptying the Trash first, so it never erases what the other jobs are about to move there.
    static func ordered(_ jobs: [CleanupJob], home: String) -> [CleanupJob] {
        let trash = DataVolume.spellings(of: TrashFolder.path(inHome: home))
        return jobs.filter { trash.contains($0.path) } + jobs.filter { !trash.contains($0.path) }
    }

    private static func nodes(at path: String, in trees: [FileNode]) -> [FileNode] {
        let spellings = DataVolume.spellings(of: path)
        return trees.flatMap { tree in spellings.compactMap { tree.find(path: $0) } }
    }

    private func perform(_ job: CleanupJob) async -> (failures: [String], fresh: FileNode?) {
        let cleaner = Cleaner(policy: DeletionPolicy(home: DataVolume.home(home, inTreeAt: job.path)))
        let (path, keepsFolder, mode) = (job.path, job.keepsFolder, job.mode)
        return await Task.detached(priority: .userInitiated) {
            var failures: [String] = []
            if keepsFolder {
                failures = cleaner.removeContents(of: path, mode: mode)
            } else {
                do {
                    try cleaner.remove(path, mode: mode)
                } catch {
                    failures = [Cleaner.failureMessage(for: path, error)]
                }
            }
            // Measure again instead of assuming success: some files may have survived.
            return await (failures, DiskScanner(path: path).scan())
        }.value
    }

    /// Skips the trees that do not contain the home folder.
    private func remeasureTrash(in trees: [FileNode]) async {
        guard let fresh = await DiskScanner(path: TrashFolder.path(inHome: home)).scan() else { return }
        for homeNode in Self.nodes(at: home, in: trees) {
            updateTrash(of: homeNode, with: fresh.copy())
        }
    }

    private func updateTrash(of homeNode: FileNode, with fresh: FileNode) {
        // The scanner omits small folders, so the Trash may not have a node yet.
        let trashNode = homeNode.child(named: TrashFolder.name) ?? {
            let node = FileNode(name: TrashFolder.name, isDirectory: true)
            homeNode.add(node)
            return node
        }()
        trashNode.replace(with: fresh)
    }
}
