import SwiftUI
import CoreData
import Combine

/// Main screen showing the list of habits for a selected date
struct HabitListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel: HabitListViewModel

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Habit.createdAt, ascending: true)]
    ) private var habits: FetchedResults<Habit>

    @State private var isAddingHabit = false
    @State private var habitName = ""
    @State private var showLimitWarning = false
    @State private var pendingHabitName = ""
    @State private var pendingReminderEnabled = false
    @State private var pendingReminderTime: Date?

    init(context: NSManagedObjectContext) {
        _viewModel = StateObject(wrappedValue: HabitListViewModel(context: context))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.appBackground
                    .ignoresSafeArea()

                // Main content layer
                if habits.isEmpty {
                    EmptyStateView {
                        isAddingHabit = true
                    }
                } else {
                    habitListContent
                }

                // Add habit overlay - show when habits exist OR when editing
                VStack {
                    Spacer()
                    if viewModel.isToday && (!habits.isEmpty || isAddingHabit) {
                        addHabitView
                            .padding(.horizontal, Theme.Spacing.standard)
                            .padding(.bottom, Theme.Spacing.large)
                    }
                }
            }
            .navigationDestination(for: Habit.self) { habit in
                HabitDetailView(habit: habit, context: viewContext)
            }
            .navigationTitle("Habit Builder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }
            }
            .alert("You have \(Constants.habitSoftLimit) habits", isPresented: $showLimitWarning) {
                Button("Add Anyway") {
                    viewModel.createHabit(name: pendingHabitName, reminderEnabled: pendingReminderEnabled, reminderTime: pendingReminderTime)
                    pendingHabitName = ""
                    pendingReminderEnabled = false
                    pendingReminderTime = nil
                }
                Button("Cancel", role: .cancel) {
                    pendingHabitName = ""
                    pendingReminderEnabled = false
                    pendingReminderTime = nil
                }
            } message: {
                Text("Research shows focusing on fewer habits leads to better success. Are you sure you want to add more?")
            }
        }
    }

    // MARK: - Habit List Content

    private var habitListContent: some View {
        VStack(spacing: Theme.Spacing.sm) { // Section spacing: 12px
            // Date navigation
            DateNavigationView(
                selectedDate: $viewModel.selectedDate,
                dateService: DateService.shared,
                earliestAllowedDate: viewModel.earliestHabitDate(from: Array(habits))
            )

            // Completion counter
            completionCounter

            // Habit list
            ScrollView {
                LazyVStack(spacing: Theme.Spacing.xs) { // Tighter spacing: 8px
                    ForEach(habits) { habit in
                        NavigationLink(value: habit) {
                            HabitRowView(
                                habit: habit,
                                isCompleted: viewModel.isCompleted(habit, on: viewModel.selectedDate),
                                isDisabled: viewModel.isPastDate,
                                onToggle: {
                                    viewModel.toggleCompletion(for: habit)
                                },
                                onDelete: {
                                    viewModel.deleteHabit(habit)
                                },
                                onEdit: {
                                    habitName = habit.name
                                    viewModel.editingHabit = habit
                                    isAddingHabit = true
                                }
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(.horizontal, Theme.Spacing.md) // 16px
                .padding(.top, Theme.Spacing.sm) // 12px
                .padding(.bottom, Theme.Spacing.xxl) // More space for add button: 32px
            }
        }
    }

    // MARK: - Completion Counter

    private var completionCounter: some View {
        let count = viewModel.completionCount(for: Array(habits))
        let isComplete = count.total > 0 && count.completed == count.total

        return HStack {
            Text("\(count.completed)/\(count.total) completed")
                .font(Theme.Typography.subheadline) // More prominent: 15pt medium
                .foregroundColor(isComplete ? Theme.AccentColors.primary : Theme.Colors.secondaryText)
                .animation(Theme.Animations.smoothTransition, value: count.completed)

            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.lg) // 20px
        .padding(.vertical, Theme.Spacing.sm) // 12px
        .background(
            RoundedRectangle(cornerRadius: Theme.CornerRadius.sm) // 8px
                .fill(Theme.Backgrounds.counterBackground)
        )
        .padding(.horizontal, Theme.Spacing.md) // Inset from edges
    }

    // MARK: - Add Habit View

    private var addHabitView: some View {
        AddHabitView(
            isAdding: $isAddingHabit,
            habitName: $habitName,
            isEditMode: viewModel.editingHabit != nil,
            initialReminderEnabled: viewModel.editingHabit?.reminderEnabled ?? false,
            initialReminderTime: viewModel.editingHabit?.reminderTime,
            onSave: { name, reminderEnabled, reminderTime in
                if let editingHabit = viewModel.editingHabit {
                    viewModel.updateHabit(editingHabit, name: name, reminderEnabled: reminderEnabled, reminderTime: reminderTime)
                    viewModel.editingHabit = nil
                } else {
                    // Check habit limit before creating
                    if habits.count >= Constants.habitSoftLimit {
                        pendingHabitName = name
                        pendingReminderEnabled = reminderEnabled
                        pendingReminderTime = reminderTime
                        showLimitWarning = true
                    } else {
                        viewModel.createHabit(name: name, reminderEnabled: reminderEnabled, reminderTime: reminderTime)
                    }
                }
            },
            onCancel: {
                viewModel.editingHabit = nil
            }
        )
        .environmentObject(NotificationManager.shared)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}

// MARK: - Preview

#Preview {
    HabitListView(context: PersistenceController.preview.container.viewContext)
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
