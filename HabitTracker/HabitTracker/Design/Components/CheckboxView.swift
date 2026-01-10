import SwiftUI

/// Custom checkbox view with haptic feedback and animations
struct CheckboxView: View {
    let isCompleted: Bool
    let isDisabled: Bool
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: performAction) {
            ZStack {
                // Background circle
                Circle()
                    .fill(backgroundColor)
                    .frame(width: Constants.checkboxSize, height: Constants.checkboxSize)

                // Checkmark icon
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .disabled(isDisabled)
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isCompleted)
        .sensoryFeedback(.selection, trigger: isCompleted)
    }

    private var backgroundColor: Color {
        if isDisabled {
            return Theme.Colors.disabledGray
        } else if isCompleted {
            return Theme.Colors.accentOrange
        } else {
            return Theme.Colors.lightGray
        }
    }

    private func performAction() {
        guard !isDisabled else { return }

        // Visual feedback
        isPressed = true

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        // Execute action
        action()

        // Reset press state
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            isPressed = false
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
