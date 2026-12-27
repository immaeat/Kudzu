import SwiftUI

extension View {
    /// Asks for confirmation while `nodes` is not empty and moves them to the Trash if the user agrees.
    func trashConfirmation(for nodes: Binding<[FileNode]>) -> some View {
        modifier(TrashConfirmation(nodes: nodes))
    }
}

private struct TrashConfirmation: ViewModifier {
    private static let shownPaths = 5

    @Environment(AppModel.self) private var model
    @Binding var nodes: [FileNode]

    func body(content: Content) -> some View {
        content.confirmationDialog(title, isPresented: isPresented, presenting: nodes) { nodes in
            Button("Move to Trash", role: .destructive) { model.moveToTrash(nodes) }
            Button("Cancel", role: .cancel) {}
        } message: { nodes in
            Text(message(nodes))
        }
    }

    private var isPresented: Binding<Bool> {
        Binding(
            get: { !nodes.isEmpty },
            set: {
                if !$0 {
                    nodes = []
                }
            }
        )
    }

    private var title: String {
        nodes.count == 1
            ? String(localized: "Move “\(nodes[0].displayName)” to Trash?")
            : String(localized: "Move selected items (\(nodes.count)) to Trash?")
    }

    private func message(_ nodes: [FileNode]) -> String {
        var lines = nodes.prefix(Self.shownPaths).map(\.path)
        if nodes.count > Self.shownPaths {
            lines.append(String(localized: "and \(nodes.count - Self.shownPaths) more"))
        }
        lines.append(nodes.reduce(Int64(0)) { $0 + $1.size }.formattedSize)
        return lines.joined(separator: "\n")
    }
}
