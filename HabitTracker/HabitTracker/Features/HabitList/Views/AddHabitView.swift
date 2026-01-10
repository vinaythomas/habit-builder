import SwiftUI

/// Inline view for adding or editing a habit
struct AddHabitView: View {
    @Binding var isAdding: Bool
    @Binding var habitName: String
    let isEditMode: Bool
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool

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
        HStack(spacing: Theme.Spacing.medium) {
            // Text field
            TextField(isEditMode ? "Edit habit name" : "New habit name", text: $habitName)
                .font(Theme.Typography.body)
                .focused($isFocused)
                .onChange(of: habitName) { oldValue, newValue in
                    // Enforce character limit
                    if newValue.count > Constants.maxHabitNameLength {
                        habitName = String(newValue.prefix(Constants.maxHabitNameLength))

                        // Haptic feedback on limit reached
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.warning)
                    }
                }
                .onSubmit {
                    saveHabit()
                }

            // Character count
            Text("\(habitName.count)/\(Constants.maxHabitNameLength)")
                .font(Theme.Typography.caption)
                .foregroundColor(habitName.count >= Constants.maxHabitNameLength ? Theme.Colors.accentOrange : Theme.Colors.secondaryText)
                .monospacedDigit()

            // Save button
            Button(action: saveHabit) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(canSave ? Theme.Colors.accentOrange : Theme.Colors.disabledGray)
            }
            .disabled(!canSave)

            // Cancel button
            Button(action: cancel) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
        }
        .padding(Constants.cardPadding)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Constants.cardCornerRadius)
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
            HStack(spacing: Theme.Spacing.medium) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                Text("Add Habit")
                    .font(Theme.Typography.button)
            }
            .foregroundColor(Theme.Colors.accentOrange)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Constants.cardPadding)
        .background(Theme.Colors.cardBackground.opacity(0.5))
        .cornerRadius(Constants.cardCornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.cardCornerRadius)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                .foregroundColor(Theme.Colors.accentOrange.opacity(0.3))
        )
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
