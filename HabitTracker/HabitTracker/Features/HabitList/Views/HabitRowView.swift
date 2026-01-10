import SwiftUI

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
        HStack(spacing: Theme.Spacing.sm) { // Tighter spacing: 12px
            // Checkbox
            CheckboxView(
                isCompleted: isCompleted,
                isDisabled: isDisabled,
                action: onToggle
            )

            // Habit name with enhanced typography
            Text(habit.name)
                .font(Theme.Typography.bodyMedium) // Medium weight for hierarchy
                .foregroundColor(isDisabled ? Theme.Colors.secondaryText : Theme.Colors.primaryText)
                .lineLimit(2)
                .opacity(isDisabled ? 0.6 : 1.0)

            Spacer()
        }
        .frame(minHeight: 68) // Comfortable touch target
        .padding(Theme.Spacing.lg) // More breathing room: 20px
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.md) // 12px
        .modifier(CardElevationModifier()) // Enhanced elevation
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

// MARK: - Elevation Modifier

struct CardElevationModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(
                color: Color.black.opacity(0.06),
                radius: 3,
                x: 0,
                y: 2
            )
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
