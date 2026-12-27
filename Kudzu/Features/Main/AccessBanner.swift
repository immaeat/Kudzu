import SwiftUI

/// Warns that the results are incomplete because some folders could not be read.
struct AccessBanner: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "lock.trianglebadge.exclamationmark")
                .foregroundStyle(.yellow)
            Text(
                "Folders without access: \(model.deniedCount). Their size is not included — give the app Full Disk Access and relaunch it."
            )
            .font(.callout)
            Spacer()
            Button("Open System Settings", systemImage: "gearshape") { SystemActions.openFullDiskAccessSettings() }
                .actionButtons()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.yellow.opacity(0.12))
    }
}
