/// How cleanup groups are presented; the rules for deleting their items live in the domain layer.
extension CleanupGroup {
    var title: String {
        switch self {
        case .trash: String(localized: "Trash")
        case .caches: String(localized: "Caches and logs")
        case .developer: String(localized: "Development")
        case .review: String(localized: "Review manually")
        }
    }

    var icon: String {
        switch self {
        case .trash: "trash"
        case .caches: "shippingbox"
        case .developer: "hammer"
        case .review: "eye"
        }
    }

    var explanation: String {
        switch self {
        case .trash: String(localized: "Can only be deleted permanently")
        case .caches: String(
                localized: "Apps will recreate them. It is best to quit an app before cleaning up its data"
            )
        case .developer: String(
                localized: "Caches and dependencies will be downloaded again. Review the items marked with an eye first"
            )
        case .review: String(
                localized: "This may include data you need — the choice is yours, nothing here is selected automatically"
            )
        }
    }

    /// Number of items shown until the group is expanded. Technical data stays out of the way.
    var collapsedCount: Int {
        self == .developer ? 0 : 6
    }
}
