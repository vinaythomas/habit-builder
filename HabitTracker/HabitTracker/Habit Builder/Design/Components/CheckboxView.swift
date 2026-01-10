import SwiftUI


/// Custom checkbox view with haptic feedback and enhanced animations
struct CheckboxView: View {
    let isCompleted: Bool
    let isDisabled: Bool
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: performAction) {
            ZStack {
                // Background circle with smooth color transition
                Circle()
                    .fill(backgroundColor)
                    .frame(width: Constants.checkboxSize, height: Constants.checkboxSize)
                    .animation(Theme.Animations.smoothTransition, value: isCompleted)

                // Enhanced checkmark with scale animation
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .scaleEffect(isCompleted ? 1.0 : 0.5)
                        .opacity(isCompleted ? 1.0 : 0)
                        .animation(
                            Theme.Animations.bouncy.delay(0.05),
                            value: isCompleted
                        )
                }
            }
        }
        .disabled(isDisabled)
        .scaleEffect(isPressed ? 0.92 : 1.0) // Less aggressive press
        .animation(Theme.Animations.quickFeedback, value: isPressed)
        .animation(Theme.Animations.bouncy, value: isCompleted)
        .sensoryFeedback(.selection, trigger: isCompleted)
    }

    private var backgroundColor: Color {
        if isDisabled {
            return Theme.Colors.disabledGray
        } else if isCompleted {
            return Theme.AccentColors.primary
        } else {
            return Theme.Colors.lightGray
        }
    }

    private func performAction() {
        guard !isDisabled else { return }

        // Visual feedback
        withAnimation(Theme.Animations.quickFeedback) {
            isPressed = true
        }

        // Execute action
        action()

        // Reset press state
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(Theme.Animations.quickFeedback) {
                isPressed = false
            }
        }
    }
}

// MARK: - Preview

#Preview("Checkbox States") {
    VStack(spacing: 30) {
        CheckboxView(isCompleted: false, isDisabled: false) {
            print("Unchecked tapped")
        }

        CheckboxView(isCompleted: true, isDisabled: false) {
            print("Checked tapped")
        }

        CheckboxView(isCompleted: false, isDisabled: true) {
            print("Disabled tapped")
        }

        CheckboxView(isCompleted: true, isDisabled: true) {
            print("Checked disabled tapped")
        }
    }
    .padding()
}
