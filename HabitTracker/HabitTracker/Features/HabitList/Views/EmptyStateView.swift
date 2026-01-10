import SwiftUI

/// Empty state view shown when no habits exist
struct EmptyStateView: View {
    let onAddHabit: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.large) {
            Spacer()

            // Icon
            Image(systemName: "checklist")
                .font(.system(size: 64))
                .foregroundColor(Theme.Colors.secondaryText.opacity(0.5))

            // Title
            Text("No Habits Yet")
                .font(Theme.Typography.title)
                .foregroundColor(Theme.Colors.primaryText)

            // Description
            Text("Start building better habits.\nAdd your first one below.")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.extraLarge)

            // Add button
            Button(action: onAddHabit) {
                HStack(spacing: Theme.Spacing.medium) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("Add Your First Habit")
                        .font(Theme.Typography.button)
                }
                .foregroundColor(.white)
                .padding(.horizontal, Theme.Spacing.large)
                .padding(.vertical, 14)
                .background(Theme.Colors.accentOrange)
                .cornerRadius(Theme.CornerRadius.standard)
            }
            .padding(.top, Theme.Spacing.small)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Preview

#Preview {
    EmptyStateView {
        print("Add first habit tapped")
    }
    .background(Theme.Colors.appBackground)
}
