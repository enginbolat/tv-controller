import SwiftUI

/// Rounded search input with a clear button.
struct SearchField: View {
    let placeholder: String
    @Binding var text: String
    let onClear: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.searchPadding) {
            Image(systemName: Icons.search)
                .foregroundStyle(Theme.Colors.textSecondary)

            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(Theme.Fonts.label())
                .foregroundStyle(Theme.Colors.textPrimary)
                .autocorrectionDisabled()

            if !text.isEmpty {
                Button(action: onClear) {
                    Image(systemName: Icons.clear)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.Apps.clearSearch)
            }
        }
        .padding(.horizontal, Theme.Spacing.mediumSpacing)
        .frame(height: Theme.Size.searchInputHeight)
        .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.textInput))
    }
}

#Preview {
    SearchFieldPreview()
        .padding(Theme.Spacing.pagePadding)
        .background(Theme.Colors.background)
}

private struct SearchFieldPreview: View {
    @State private var text = ""
    var body: some View {
        SearchField(placeholder: L10n.Apps.searchPlaceholder, text: $text) { text = "" }
    }
}
