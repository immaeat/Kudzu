import Foundation

/// Measures a folder like `du -x`: counts allocated blocks, stays on one volume,
/// does not follow symlinks and counts hard links once.
///
/// The top levels are listed sequentially (`split`), the subtrees below them are walked in parallel (`walk`),
/// and then the sizes are summed back up (`collect`). An instance is meant for a single scan.
///
/// `@unchecked Sendable`: mutable state is guarded by `lock`, and each subtree is built by exactly one thread.
final class DiskScanner: @unchecked Sendable {
    struct Progress: Sendable {
        var items = 0
        var bytes: Int64 = 0
        /// Folders that could not be read, usually because of missing privacy permissions.
        var denied = 0
        var currentPath = ""
    }

    /// Identifies a file regardless of how many hard links point to it.
    private struct Inode: Hashable { let dev: dev_t; let ino: ino_t }

    /// Folders and files below these thresholds get no node and only count towards the parent's size.
    static let minDirectorySize: Int64 = 1_000_000
    static let minFileSize: Int64 = 10_000_000
    /// Folders above this depth are listed sequentially; those at this depth become parallel work units.
    private static let splitDepth = 3

    private let rootPath: String
    private let lock = NSLock()
    private var state = Progress()
    private var isCancelled = false
    private var seenHardLinks = Set<Inode>()

    init(path: String) {
        rootPath = path
    }

    var progress: Progress {
        lock.withLock { state }
    }

    func cancel() {
        lock.withLock { isCancelled = true }
    }

    /// Returns nil if the path does not exist or the scan was cancelled.
    func scan() async -> FileNode? {
        // The walk blocks its thread for a long time, so keep it off the Swift concurrency pool.
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                continuation.resume(returning: self.run())
            }
        }
    }

    private func run() -> FileNode? {
        // Do not download files evicted to iCloud just to measure them.
        setiopolicy_np(
            IOPOL_TYPE_VFS_MATERIALIZE_DATALESS_FILES,
            IOPOL_SCOPE_PROCESS,
            IOPOL_MATERIALIZE_DATALESS_FILES_OFF
        )

        var info = stat()
        guard lstat(rootPath, &info) == 0 else { return nil }
        let isDirectory = info.st_mode & S_IFMT == S_IFDIR
        let root = FileNode(name: rootPath, isDirectory: isDirectory, size: Int64(info.st_blocks) * 512)
        guard isDirectory else { return root }

        var units: [(FileNode, String)] = []
        split(root, path: rootPath, depth: 0, device: info.st_dev, into: &units)
        DispatchQueue.concurrentPerform(iterations: units.count) { [units] index in
            let (node, path) = units[index]
            walk(node, path: path)
        }
        guard !lock.withLock({ isCancelled }) else { return nil }
        collect(root, depth: 0)
        return root
    }

    /// Builds the top of the tree and collects the folders to be walked in parallel into `units`.
    private func split(
        _ node: FileNode,
        path: String,
        depth: Int,
        device: dev_t,
        into units: inout [(FileNode, String)]
    ) {
        guard depth < Self.splitDepth else {
            units.append((node, path))
            return
        }
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: path) else {
            lock.withLock { state.denied += 1 }
            return
        }
        for name in names {
            let childPath = path == "/" ? "/" + name : path + "/" + name
            var info = stat()
            guard lstat(childPath, &info) == 0, info.st_dev == device else { continue }
            if info.st_mode & S_IFMT == S_IFDIR {
                let child = FileNode(name: name, isDirectory: true, size: Int64(info.st_blocks) * 512)
                node.add(child)
                split(child, path: childPath, depth: depth + 1, device: device, into: &units)
            } else {
                let size = allocatedSize(info)
                // `collect` adds the size of files that have a node; smaller ones are added right away.
                if size >= Self.minFileSize {
                    node.add(FileNode(name: name, isDirectory: false, size: size))
                } else {
                    node.size += size
                }
                lock.withLock { state.items += 1; state.bytes += size }
            }
        }
    }

    /// Sums up the top levels once the parallel walk is done.
    private func collect(_ node: FileNode, depth: Int) {
        guard depth < Self.splitDepth, node.isDirectory else { return }
        for child in node.children {
            collect(child, depth: depth + 1)
            node.size += child.size
        }
        prune(node)
    }

    private func prune(_ node: FileNode) {
        node.children.removeAll { $0.isDirectory && $0.size < Self.minDirectorySize }
        node.sortChildren()
    }

    /// Walks a whole subtree on the current thread, filling `start` in.
    private func walk(_ start: FileNode, path: String) {
        guard let cPath = strdup(path) else { return }
        defer { free(cPath) }
        var arguments: [UnsafeMutablePointer<CChar>?] = [cPath, nil]
        guard let stream = fts_open(&arguments, FTS_PHYSICAL | FTS_NOCHDIR | FTS_XDEV, nil) else { return }
        defer { fts_close(stream) }

        // Folders from `start` down to the one being read. A folder joins its parent once fully measured.
        var stack: [FileNode] = []
        // Progress is published in batches to avoid contention on the lock.
        var pending = Progress()
        defer { _ = flush(&pending, path: path) }

        while let entry = fts_read(stream) {
            pending.items += 1
            switch Int32(entry.pointee.fts_info) {
            case FTS_D:
                if stack.isEmpty {
                    stack.append(start)
                } else {
                    let blocks = Int64(entry.pointee.fts_statp.pointee.st_blocks)
                    stack.append(FileNode(name: Self.name(of: entry), isDirectory: true, size: blocks * 512))
                }
            case FTS_DP, FTS_DNR:
                if Int32(entry.pointee.fts_info) == FTS_DNR {
                    pending.denied += 1
                }
                guard let done = stack.popLast() else { break }
                done.sortChildren()
                if let parent = stack.last {
                    parent.size += done.size
                    if done.size >= Self.minDirectorySize {
                        parent.add(done)
                    }
                }
            case FTS_F, FTS_SL, FTS_SLNONE, FTS_DEFAULT:
                let size = allocatedSize(entry.pointee.fts_statp.pointee)
                pending.bytes += size
                guard let parent = stack.last else { break }
                parent.size += size
                if size >= Self.minFileSize {
                    parent.add(FileNode(name: Self.name(of: entry), isDirectory: false, size: size))
                }
            default:
                break
            }
            if pending.items >= 2000, !flush(&pending, path: stack.last?.name ?? path) {
                return
            }
        }
    }

    /// Publishes accumulated progress. Returns false if the scan was cancelled.
    private func flush(_ pending: inout Progress, path: String) -> Bool {
        lock.withLock {
            state.items += pending.items
            state.bytes += pending.bytes
            state.denied += pending.denied
            state.currentPath = path
            pending = Progress()
            return !isCancelled
        }
    }

    /// Returns 0 for a hard link to a file that has already been counted.
    private func allocatedSize(_ info: stat) -> Int64 {
        if info.st_nlink > 1 {
            let inode = Inode(dev: info.st_dev, ino: info.st_ino)
            guard lock.withLock({ seenHardLinks.insert(inode).inserted }) else { return 0 }
        }
        return Int64(info.st_blocks) * 512
    }

    private static func name(of entry: UnsafeMutablePointer<FTSENT>) -> String {
        // fts_name is a flexible array member, which Swift cannot import safely, so use the path instead.
        String(cString: entry.pointee.fts_path).lastPathComponent
    }
}
