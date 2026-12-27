/// Screens listed in the sidebar, in display order.
///
/// To add a screen, add a case here and return its view from `ContentView.sectionContent`.
enum AppSection: CaseIterable, Identifiable {
    case overview, folders, growth, files, cleanup

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .overview: String(localized: "Overview")
        case .folders: String(localized: "Folder map")
        case .growth: String(localized: "What has grown")
        case .files: String(localized: "Large files")
        case .cleanup: String(localized: "Cleanup")
        }
    }

    var icon: String {
        switch self {
        case .overview: "chart.pie"
        case .folders: "square.grid.2x2"
        case .growth: "chart.line.uptrend.xyaxis"
        case .files: "doc"
        case .cleanup: "sparkles"
        }
    }
}
