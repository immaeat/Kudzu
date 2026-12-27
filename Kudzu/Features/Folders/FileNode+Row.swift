import SwiftUI

extension FileNode {
    /// Symbol name for the node on the folder screen.
    var icon: String {
        isDirectory ? "folder.fill" : "doc.fill"
    }
}

extension View {
    /// Keeps `hovered` equal to `node` while the pointer is over the view.
    func tracksHover(of node: FileNode, in hovered: Binding<FileNode?>) -> some View {
        onHover { isInside in
            if isInside {
                hovered.wrappedValue = node
            } else if hovered.wrappedValue == node {
                hovered.wrappedValue = nil
            }
        }
    }
}
