/// What is selected in the sidebar.
enum SidebarItem: Hashable {
    case section(AppSection)
    /// Absolute path of a favorite or scanned folder; its map is shown.
    case location(String)
}
