import SwiftUI

/// Main window: sidebar, toolbar and the content of the selected section.
struct ContentView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 210, ideal: 250)
        } detail: {
            detail
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .navigationTitle(title)
                .navigationSubtitle(model.section == .cleanup ? "" : model.rootPath.abbreviatedPath)
                .toolbar { scanButtons }
        }
        .disabled(model.isCleaning)
        .alert("Cleanup complete", isPresented: isShowingReport) {
            Button("OK") {}
        } message: {
            Text(model.report ?? "")
        }
    }

    private var scanButtons: some ToolbarContent {
        ToolbarItemGroup {
            Button("Another folder", systemImage: "folder") { model.chooseFolder() }
                .help("Scan another folder (⌘O)")
                .disabled(model.isBusy)
            Button("Scan", systemImage: "arrow.clockwise") { model.scan() }
                .help(model.favorites.paths.isEmpty ? "Scan again (⌘R)" : "Refresh favorites (⌘R)")
                .disabled(model.isBusy)
        }
    }

    /// Whatever the app can show right now: scan progress, scan results or the welcome screen.
    @ViewBuilder private var detail: some View {
        if model.isScanning {
            ScanningView(session: model.scanSession)
        } else if model.section == .cleanup || model.root != nil {
            VStack(spacing: 0) {
                if model.deniedCount > 0 {
                    AccessBanner()
                }
                sectionContent
            }
            .overlay {
                if model.isCleaning {
                    ProgressView("Cleaning up…")
                        .padding(28)
                        .background(.regularMaterial, in: .rect(cornerRadius: 14))
                }
            }
        } else if case let .location(path) = model.sidebarItem {
            UnscannedLocationView(path: path)
        } else {
            WelcomeView()
        }
    }

    @ViewBuilder private var sectionContent: some View {
        // Cleanup has data of its own and does not depend on the current location.
        if model.section == .cleanup {
            CleanupView()
        } else if let root = model.root {
            switch model.section {
            case .overview: OverviewView(root: root)
            case .folders: FoldersView(folder: model.currentFolder ?? root).id(model.treeRevision)
            case .growth: GrowthView().id(model.treeRevision)
            case .files: LargeFilesView()
            case .cleanup: EmptyView()
            }
        }
    }

    private var title: String {
        if case let .location(path) = model.sidebarItem {
            model.title(of: path)
        } else {
            model.section.title
        }
    }

    private var isShowingReport: Binding<Bool> {
        Binding(
            get: { model.report != nil },
            set: {
                if !$0 {
                    model.report = nil
                }
            }
        )
    }
}
