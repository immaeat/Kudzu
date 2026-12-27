import SwiftUI

extension View {
    /// Shape and size shared by all buttons in the window content: a large capsule with an icon and a title.
    ///
    /// The main action of a screen is also `.borderedProminent`. Toolbars, menus, dialogs and compact row buttons
    /// keep the system look.
    func actionButtons() -> some View {
        controlSize(.large).buttonBorderShape(.capsule)
    }
}
