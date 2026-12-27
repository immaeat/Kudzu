import Foundation

enum DeletionMode {
    case trash, permanent
}

/// Section of the cleanup screen an item belongs to. How carefully an item is deleted is decided by the item itself.
enum CleanupGroup: CaseIterable, Identifiable {
    case trash, caches, developer, review

    var id: Self {
        self
    }
}

/// Something the app suggests cleaning up, backed by a node of a scanned tree.
struct CleanupItem: Identifiable {
    let node: FileNode
    let title: String
    let group: CleanupGroup
    var hint: String?
    /// Delete the contents but leave the folder itself in place.
    var keepsFolder = false
    /// Must be cleaned with its own tool: the app shows the size and path but never deletes it.
    var manualOnly = false
    /// Set for items outside the `review` group that may still hold data the user needs.
    var isValuable = false

    var id: String {
        node.path
    }

    /// The data is not certain to be recreated, so the user has to look at it first.
    var needsReview: Bool {
        group == .review || isValuable || manualOnly
    }

    /// Whether the data is recreated automatically, so it can be bulk-selected and deleted permanently.
    var isSafe: Bool {
        group != .trash && !needsReview
    }

    /// The mode actually applied when the user asks for `requested`.
    ///
    /// The Trash can only be emptied, while data that needs a manual check must always stay recoverable.
    func deletionMode(requested: DeletionMode) -> DeletionMode {
        if group == .trash {
            return .permanent
        }
        return needsReview ? .trash : requested
    }
}

extension Sequence<CleanupItem> {
    var totalSize: Int64 {
        reduce(0) { $0 + $1.node.size }
    }
}
