import SwiftUI
import Combine

/// Empty state view shown when no habits exist
struct EmptyStateView: View {
    let onAddHabit: () -> Void

    @State private var isFloating = false
    @State private var opacity: Double = 0
    @State private var buttonScale: CGFloat = 1.0

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) { // Generous spacing: 24px
            Spacer()

            // Icon with floating animation
            Image(systemName: "checklist")
                .font(.system(size: 72, weight: .thin)) // Larger, ethereal feel
                .foregroundColor(Theme.Colors.secondaryText.opacity(0.5))
                .offset(y: isFloating ? -8 : 0)
                .animation(
                    Animation.easeInOut(duration: 2.5)
                        .repeatForever(autoreverses: true),
                    value: isFloating
                )

            // Title with enhanced typography
            Text("No Habits Yet")
                .font(Theme.Typography.title2) // 20pt semibold rounded
                .foregroundColor(Theme.Colors.primaryText)

            // Description
            Text("Start building better habits.\nAdd your first one below.")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xxl) // 32px

            // Add button with pulse animation
            Button(action: onAddHabit) {
                HStack(spacing: Theme.Spacing.sm) { // Tighter spacing: 12px
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("Add your first habit")
                        .font(Theme.Typography.bodyMedium) // Medium weight for emphasis
                }
                .foregroundColor(.white)
                .padding(.horizontal, Theme.Spacing.lg) // 20px
                .padding(.vertical, 14)
                .background(Theme.AccentColors.primary)
                .cornerRadius(Theme.CornerRadius.md) // 12px
            }
            .scaleEffect(buttonScale)
            .animation(Theme.Animations.quickFeedback, value: buttonScale)
            .padding(.top, Theme.Spacing.xs) // 8px

            Spacer()
        }
        .opacity(opacity)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Backgrounds.emptyStateGradient) // Subtle gradient
        .onAppear {
            // Fade-in animation
            withAnimation(Theme.Animations.smoothTransition) {
                opacity = 1.0
            }

            // Start floating animation
            isFloating = true

            // Subtle pulse every 3 seconds
            Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
                withAnimation(Theme.Animations.quickFeedback) {
                    buttonScale = 1.05
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(Theme.Animations.quickFeedback) {
                        buttonScale = 1.0
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    EmptyStateView {
        print("Add first habit tapped")
    }
    .background(Theme.Colors.appBackground)
}
