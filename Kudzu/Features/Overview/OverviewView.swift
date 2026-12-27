import SwiftUI

/// Summary of the disk, the scanned folder and what can be cleaned up.
struct OverviewView: View {
    @Environment(AppModel.self) private var model
    let root: FileNode
    /// Nesting level of the folders being compared. Kept here because the cards are rebuilt with every tree change.
    @State private var depth = 2
    @State private var pendingTrash: [FileNode] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                DiskCard(disk: model.disk, scanned: root.size)
                HStack(alignment: .top, spacing: 16) {
                    CompositionCard(root: root)
                    CleanupSummaryCard()
                }
                .fixedSize(horizontal: false, vertical: true)
                TopFoldersCard(root: root, depth: $depth, pendingTrash: $pendingTrash)
            }
            .padding(20)
            .id(model.treeRevision)
        }
        .trashConfirmation(for: $pendingTrash)
    }
}
