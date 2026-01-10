import SwiftUI
import Combine
import CoreData

/// Individual habit row view with checkbox and name
struct HabitRowView: View {
    let habit: Habit
    let isCompleted: Bool
    let isDisabled: Bool
    let onToggle: () -> Void
    let onDelete: () -> Void
    let onEdit: () -> Void

    @State private var showDeleteConfirmation = false
    @State private var habitNameForDialog: String = ""

    var body: some View {
        if !habit.isDeleted {
            HStack(spacing: Theme.Spacing.standard) {
                // Checkbox
                CheckboxView(
                    isCompleted: isCompleted,
                    isDisabled: isDisabled,
                    action: onToggle
                )

                // Habit name
                Text(habit.name)
                    .font(Theme.Typography.body)
                    .foregroundColor(isDisabled ? Theme.Colors.secondaryText : Theme.Colors.primaryText)
                    .lineLimit(2)
                    .opacity(isDisabled ? 0.6 : 1.0)

                Spacer()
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
            .contextMenu {
                if !isDisabled {
                    Button {
                        onEdit()
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        habitNameForDialog = habit.name
                        showDeleteConfirmation = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
            .confirmationDialog(
                "Delete \"\(habitNameForDialog)\"?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    onDelete()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove the habit from all future days. Past logs will be preserved.")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        HabitRowView(
            habit: {
                let habit = Habit(context: PersistenceController.preview.container.viewContext)
                habit.id = UUID()
                habit.name = "Walk 10k steps"
                habit.createdAt = Date()
                return habit
            }(),
            isCompleted: false,
            isDisabled: false,
            onToggle: {},
            onDelete: {},
            onEdit: {}
        )

        HabitRowView(
            habit: {
                let habit = Habit(context: PersistenceController.preview.container.viewContext)
                habit.id = UUID()
                habit.name = "Drink 8 glasses of water"
                habit.createdAt = Date()
                return habit
            }(),
            isCompleted: true,
            isDisabled: false,
            onToggle: {},
            onDelete: {},
            onEdit: {}
        )

        HabitRowView(
            habit: {
                let habit = Habit(context: PersistenceController.preview.container.viewContext)
                habit.id = UUID()
                habit.name = "Read for 30 minutes"
                habit.createdAt = Date()
                return habit
            }(),
            isCompleted: true,
            isDisabled: true,
            onToggle: {},
            onDelete: {},
            onEdit: {}
        )
    }
    .padding()
    .background(Theme.Colors.appBackground)
}
