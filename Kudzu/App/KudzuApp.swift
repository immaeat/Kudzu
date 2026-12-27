import SwiftUI

@main
struct KudzuApp: App {
    @State private var model: AppModel

    init() {
        AppLanguage.applyDefault()
        _model = State(initialValue: AppModel(favorites: Favorites()))
    }

    var body: some Scene {
        Window("Kudzu", id: "main") {
            ContentView()
                .environment(model)
                .frame(minWidth: 960, minHeight: 620)
        }
        .defaultSize(width: 1180, height: 800)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Scan") { model.scan() }
                    .keyboardShortcut("r")
                    .disabled(model.isBusy)
                Button("Scan home folder") { model.scanHome() }
                    .keyboardShortcut("r", modifiers: [.command, .shift])
                    .disabled(model.isBusy)
                Button("Scan another folder…") { model.chooseFolder() }
                    .keyboardShortcut("o")
                    .disabled(model.isBusy)
                Divider()
                Button("Add to favorites…") { model.chooseFavorite() }
                    .keyboardShortcut("d")
                    .disabled(model.isBusy)
            }
        }

        Settings {
            SettingsView()
                .environment(model)
        }
    }
}
