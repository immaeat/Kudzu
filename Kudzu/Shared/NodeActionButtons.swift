import SwiftUI

/// Compact "Show in Finder" and "Move to Trash" buttons for a list row.
struct NodeActionButtons: View {
    @Environment(AppModel.self) private var model
    let node: FileNode
    @Binding var pendingTrash: [FileNode]

    var body: some View {
        let refusal = model.refusal(for: node)
        Group {
            Button("Show in Finder", systemImage: "arrow.up.forward.square") { model.reveal([node]) }
                .help("Show in Finder")
            Button("Move to Trash", systemImage: "trash") { pendingTrash = [node] }
                .disabled(refusal != nil)
                .help(refusal ?? String(localized: "Move to Trash"))
        }
        .buttonStyle(.borderless)
        .labelStyle(.iconOnly)
    }
}
