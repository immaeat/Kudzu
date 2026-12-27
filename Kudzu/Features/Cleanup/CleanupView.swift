import SwiftUI

/// Suggested cleanup items by group, with selection and confirmation.
struct CleanupView: View {
    private static let itemsInConfirmation = 6

    @Environment(AppModel.self) private var model
    @State private var isConfirming = false
    @State private var expanded = Set<CleanupGroup>()

    private var selected: [CleanupItem] {
        model.cleanup.selectedItems
    }

    var body: some View {
        if model.hasCleanupData {
            content
        } else {
            invitation
        }
    }

    private var invitation: some View {
        ContentUnavailableView {
            Label("What can be deleted?", systemImage: "sparkles")
        } description: {
            Text(
                "The app will check the Trash, caches, logs and other known places. There is no need to scan the entire disk."
            )
        } actions: {
            Button("Check", systemImage: "magnifyingglass") { model.scanCleanup() }
                .buttonStyle(.borderedProminent)
                .actionButtons()
        }
    }

    private var content: some View {
        Form {
            ForEach(CleanupGroup.allCases) { group in
                let items = model.cleanup.items.filter { $0.group == group }
                if !items.isEmpty {
                    CleanupGroupSection(group: group, items: items, isExpanded: isExpanded(group))
                }
            }
        }
        .formStyle(.grouped)
        .overlay {
            if model.cleanup.items.isEmpty {
                ContentUnavailableView(
                    "Nothing to clean up",
                    systemImage: "sparkles",
                    description: Text("No large caches or temporary data found")
                )
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .confirmationDialog("Clean up \(selected.totalSize.formattedSize)?", isPresented: $isConfirming) {
            confirmationButtons
        } message: {
            Text(confirmation)
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button("Select safe items", systemImage: "checkmark.circle") { model.cleanup.selectSafe() }
            Button("Deselect all", systemImage: "circle") { model.cleanup.selection = [] }
                .disabled(model.cleanup.selection.isEmpty)
            Spacer()
            Text("Selected: \(selected.totalSize.formattedSize)")
                .monospacedDigit()
            Button("Clean up…", systemImage: "trash") { isConfirming = true }
                .buttonStyle(.borderedProminent)
                .disabled(selected.isEmpty)
        }
        .actionButtons()
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }

    @ViewBuilder private var confirmationButtons: some View {
        if selected.contains(where: { $0.group != .trash }) {
            Button("Move to Trash") { model.cleanSelected(mode: .trash) }
        }
        if selected.contains(where: { !$0.needsReview }) {
            Button("Delete permanently", role: .destructive) { model.cleanSelected(mode: .permanent) }
        }
        Button("Cancel", role: .cancel) {}
    }

    /// Lists what will be deleted and where the outcome differs from the button the user presses.
    private var confirmation: String {
        let limit = Self.itemsInConfirmation
        var lines = selected.prefix(limit).map { "• \($0.title) — \($0.node.size.formattedSize)" }
        if selected.count > limit {
            lines.append(String(localized: "and \(selected.count - limit) more"))
        }
        if selected.contains(where: { $0.group == .trash }) {
            lines
                .append(String(localized: "\nThe current contents of the Trash will be permanently erased either way."))
        }
        if selected.contains(where: { $0.group == .caches }) {
            lines
                .append(
                    String(
                        localized: "\nApps sometimes keep important data in their caches. You can restore it from the Trash."
                    )
                )
        }
        if selected.contains(where: \.needsReview) {
            lines.append(String(localized: "\nItems that need a review will be moved to the Trash either way."))
        }
        return lines.joined(separator: "\n")
    }

    private func isExpanded(_ group: CleanupGroup) -> Binding<Bool> {
        Binding(
            get: { expanded.contains(group) },
            set: { isExpanded in
                if isExpanded {
                    expanded.insert(group)
                } else {
                    expanded.remove(group)
                }
            }
        )
    }
}
