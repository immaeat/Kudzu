import SwiftUI

/// Shown while the current location has no scan results.
struct WelcomeView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)
            Text("What is taking up disk space?")
                .font(.title.weight(.semibold))
                .padding(.top, 14)
            Text(hint)
                .font(.body)
                .foregroundStyle(.secondary)
                .padding(.top, 6)
            actions.padding(.top, 26)
            Text("macOS may ask for access to Documents, Downloads and other folders.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 18)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: 400)
        .padding(24)
    }

    /// One main action and two equally wide alternatives below it.
    private var actions: some View {
        VStack(spacing: 10) {
            if model.favorites.paths.isEmpty {
                wideButton("Scan home folder", icon: "house") { model.scanHome() }
                    .buttonStyle(.borderedProminent)
            } else {
                wideButton("Scan favorites", icon: "star") { model.scan() }
                    .buttonStyle(.borderedProminent)
            }
            HStack(spacing: 10) {
                if model.favorites.paths.isEmpty {
                    wideButton("Add favorite…", icon: "star") { model.chooseFavorite() }
                        .help("Add a folder to favorites and keep track of its size (⌘D)")
                } else {
                    wideButton("Home folder", icon: "house") { model.scanHome() }
                        .help("Scan home folder (⇧⌘R)")
                }
                wideButton("Another folder…", icon: "folder") { model.chooseFolder() }
                    .help("Scan another folder (⌘O)")
            }
        }
        .actionButtons()
        .disabled(model.isBusy)
    }

    private func wideButton(_ title: LocalizedStringKey, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .frame(maxWidth: .infinity)
        }
    }

    private var hint: LocalizedStringKey {
        model.favorites.paths.isEmpty
            ? "Scan your entire home folder, or add only the folders you need to favorites."
            : "Scan your favorites to see what has changed."
    }
}
