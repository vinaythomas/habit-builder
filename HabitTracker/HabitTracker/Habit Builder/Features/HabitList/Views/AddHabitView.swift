import SwiftUI
import Combine


/// Inline view for adding or editing a habit
struct AddHabitView: View {
    @Binding var isAdding: Bool
    @Binding var habitName: String
    let isEditMode: Bool
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool
    @State private var isPressedSave = false
    @State private var isPressedCancel = false
    @State private var isPressedAdd = false
    @State private var borderOpacity: Double = 0.3

    init(
        isAdding: Binding<Bool>,
        habitName: Binding<String>,
        isEditMode: Bool = false,
        onSave: @escaping (String) -> Void,
        onCancel: @escaping () -> Void = {}
    ) {
        self._isAdding = isAdding
        self._habitName = habitName
        self.isEditMode = isEditMode
        self.onSave = onSave
        self.onCancel = onCancel
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isAdding {
                // Editing mode with text field
                editingView
            } else {
                // Add button
                addButtonView
            }
        }
    }

    // MARK: - Subviews

    private var editingView: some View {
        HStack(spacing: Theme.Spacing.sm) { // Tighter spacing: 12px
            // Text field
            TextField(isEditMode ? "Edit habit name" : "New habit name", text: $habitName)
                .font(Theme.Typography.body)
                .focused($isFocused)
                .onChange(of: habitName) { oldValue, newValue in
                    // Enforce character limit
                    if newValue.count > Constants.maxHabitNameLength {
                        habitName = String(newValue.prefix(Constants.maxHabitNameLength))

                        // Haptic feedback on limit reached
                       // let generator = UINotificationFeedbackGenerator()
                       // generator.notificationOccurred(.warning)
                    }
                }
                .onSubmit {
                    saveHabit()
                }

            // Character count
            Text("\(habitName.count)/\(Constants.maxHabitNameLength)")
                .font(Theme.Typography.caption2) // More subtle: 11pt medium
                .foregroundColor(habitName.count >= Constants.maxHabitNameLength ? Theme.AccentColors.primary : Theme.Colors.secondaryText)
                .monospacedDigit()

            // Save button with press animation
            Button(action: saveHabit) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(canSave ? Theme.AccentColors.primary : Theme.Colors.disabledGray)
                    .frame(width: 44, height: 44) // Generous touch target
            }
            .scaleEffect(isPressedSave ? 0.92 : 1.0)
            .animation(Theme.Animations.quickFeedback, value: isPressedSave)
            .disabled(!canSave)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in isPressedSave = true }
                    .onEnded { _ in isPressedSave = false }
            )

            // Cancel button with press animation
            Button(action: cancel) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(Theme.Colors.secondaryText)
                    .frame(width: 44, height: 44) // Generous touch target
            }
            .scaleEffect(isPressedCancel ? 0.92 : 1.0)
            .animation(Theme.Animations.quickFeedback, value: isPressedCancel)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in isPressedCancel = true }
                    .onEnded { _ in isPressedCancel = false }
            )
        }
        .padding(Theme.Spacing.lg) // More breathing room: 20px
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.md) // 12px
        .shadow(
            color: Theme.Colors.shadowColor,
            radius: Constants.shadowRadius,
            x: 0,
            y: 1
        )
        .onAppear {
            isFocused = true
        }
    }

    private var addButtonView: some View {
        Button(action: startAdding) {
            HStack(spacing: Theme.Spacing.sm) { // Tighter spacing: 12px
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                Text("Add Habit")
                    .font(Theme.Typography.bodyMedium) // Medium weight for emphasis
            }
            .foregroundColor(Theme.AccentColors.primary)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading) // Comfortable touch target
        }
        .padding(Theme.Spacing.lg) // More breathing room: 20px
        .background(Theme.Colors.cardBackground.opacity(0.5))
        .cornerRadius(Theme.CornerRadius.md) // 12px
        .overlay(
            RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                .foregroundColor(Theme.AccentColors.primary.opacity(borderOpacity))
        )
        .scaleEffect(isPressedAdd ? 0.98 : 1.0) // Subtle press feedback
        .animation(Theme.Animations.quickFeedback, value: isPressedAdd)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressedAdd = true }
                .onEnded { _ in isPressedAdd = false }
        )
        .onAppear {
            // Subtle border pulse animation
            withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                borderOpacity = 0.5
            }
        }
    }

    // MARK: - Computed Properties

    private var canSave: Bool {
        !habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Actions

    private func startAdding() {
        isAdding = true
        habitName = ""
    }

    private func saveHabit() {
        let trimmed = habitName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            onSave(trimmed)
            cancel()
        }
    }

    private func cancel() {
        isAdding = false
        habitName = ""
        isFocused = false
        onCancel()
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        AddHabitView(
            isAdding: .constant(false),
            habitName: .constant(""),
            onSave: { name in
                print("Save: \(name)")
            }
        )

        AddHabitView(
            isAdding: .constant(true),
            habitName: .constant("Walk 10k steps"),
            onSave: { name in
                print("Save: \(name)")
            }
        )

        AddHabitView(
            isAdding: .constant(true),
            habitName: .constant("This is a very long habit name that approaches the character limit"),
            isEditMode: true,
            onSave: { name in
                print("Save: \(name)")
            }
        )
    }
    .padding()
    .background(Theme.Colors.appBackground)
}
