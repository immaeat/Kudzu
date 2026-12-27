/// Everything the app suggests cleaning up, and what the user has selected from it.
struct CleanupList {
    private(set) var items: [CleanupItem] = []
    /// Identifiers of the selected items.
    var selection = Set<CleanupItem.ID>()

    var selectedItems: [CleanupItem] {
        items.filter { selection.contains($0.id) }
    }

    /// Total size of the items that can be deleted without a review.
    var safeSize: Int64 {
        items.filter(\.isSafe).totalSize
    }

    /// Replaces the items and deselects the ones that are gone.
    mutating func update(_ items: [CleanupItem]) {
        self.items = items
        selection.formIntersection(items.map(\.id))
    }

    mutating func selectSafe() {
        selection.formUnion(items.filter(\.isSafe).map(\.id))
    }
}
