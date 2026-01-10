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
                // Checkbox zone (left 20%)
                CheckboxView(
                    isCompleted: isCompleted,
                    isDisabled: isDisabled,
                    action: onToggle
                )
                .frame(width: 44, height: 44)

                // Habit name and streak
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(Theme.Typography.body)
                        .foregroundColor(isDisabled ? Theme.Colors.secondaryText : Theme.Colors.primaryText)
                        .lineLimit(2)
                        .opacity(isDisabled ? 0.6 : 1.0)

                    // Streak or "New" badge
                    if habit.isNewHabit {
                        Text("New")
                            .font(Theme.Typography.footnote)
                            .foregroundColor(Theme.Colors.secondaryText)
                    } else if habit.currentStreak > 0 {
                        Text("\(habit.currentStreak) \(habit.currentStreak == 1 ? "day" : "days")")
                            .font(Theme.Typography.footnote)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }

                Spacer()

                // Chevron indicator
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.Colors.secondaryText.opacity(0.6))
                    .padding(.trailing, 4)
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
