import SwiftUI

/// Screens, favorite folders and other scanned locations.
struct SidebarView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List(selection: selection) {
            Section {
                ForEach(AppSection.allCases) { section in
                    Label(section.title, systemImage: section.icon)
                        .tag(SidebarItem.section(section))
                }
            }
            favorites
            if !model.otherLocations.isEmpty {
                otherLocations
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            guard !model.isBusy else { return false }
            model.addFavorites(urls.filter(\.isFileURL))
            return true
        }
        .safeAreaInset(edge: .bottom) {
            SidebarDisk(disk: model.disk)
                .padding(14)
        }
    }

    private var favorites: some View {
        Section("Favorites") {
            ForEach(model.favorites.paths, id: \.self) { path in
                LocationRow(path: path)
                    .tag(SidebarItem.location(path))
                    .contextMenu {
                        commonActions(path)
                        Divider()
                        Button("Remove from favorites", systemImage: "star.slash") { model.removeFavorite(path) }
                    }
            }
            .onMove { model.favorites.move(from: $0, to: $1) }
            Button("Add folder…", systemImage: "plus") { model.chooseFavorite() }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .disabled(model.isBusy)
                .help("You can also drag a folder from Finder")
        }
    }

    private var otherLocations: some View {
        Section("Scanned") {
            ForEach(model.otherLocations, id: \.self) { path in
                LocationRow(path: path)
                    .tag(SidebarItem.location(path))
                    .contextMenu {
                        commonActions(path)
                        Divider()
                        Button("Add to favorites", systemImage: "star") {
                            model.addFavorites([URL(fileURLWithPath: path)])
                        }
                    }
            }
        }
    }

    @ViewBuilder private func commonActions(_ path: String) -> some View {
        Button("Scan", systemImage: "arrow.clockwise") { model.scan(path) }
            .disabled(model.isBusy)
        Button("Show in Finder", systemImage: "folder") {
            SystemActions.revealInFinder([URL(fileURLWithPath: path)])
        }
    }

    /// `List` reports nil when the user clicks an empty area; something must always stay selected.
    private var selection: Binding<SidebarItem?> {
        Binding(
            get: { model.sidebarItem },
            set: { item in
                switch item {
                case let .section(section): model.show(section)
                case let .location(path): model.show(path)
                case nil: break
                }
            }
        )
    }
}
