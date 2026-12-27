import SwiftUI

/// Contents of the Settings window (⌘,).
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @State private var language = AppLanguage.saved() ?? .current

    var body: some View {
        Form {
            Section {
                Picker("Language", selection: $language) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(verbatim: language.title)
                            .tag(language)
                    }
                }
                if language != .current {
                    HStack {
                        Text(
                            "The language will change after the app is relaunched. Scan results on screen will be lost."
                        )
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                        Button("Relaunch now", systemImage: "arrow.clockwise") { SystemActions.relaunch() }
                            .actionButtons()
                            .disabled(model.isBusy)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
        .onChange(of: language) { language.save() }
    }
}
