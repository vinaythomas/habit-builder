import SwiftUI
import CoreData

/// Main screen showing the list of habits for a selected date
struct HabitListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel: HabitListViewModel

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Habit.createdAt, ascending: true)],
        animation: .default
    ) private var habits: FetchedResults<Habit>

    @State private var isAddingHabit = false
    @State private var habitName = ""
    @State private var showLimitWarning = false
    @State private var pendingHabitName = ""

    init(context: NSManagedObjectContext) {
        _viewModel = StateObject(wrappedValue: HabitListViewModel(context: context))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.appBackground
                    .ignoresSafeArea()

                if habits.isEmpty {
                    EmptyStateView {
                        isAddingHabit = true
                    }
                } else {
                    habitListContent
                }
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
                    proceedWithHabitCreation()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Research shows focusing on fewer habits leads to better success. Are you sure you want to add more?")
            }
        }
    }

    // MARK: - Habit List Content

    private var habitListContent: some View {
        VStack(spacing: 0) {
            // Date navigation
            DateNavigationView(
                selectedDate: $viewModel.selectedDate,
                dateService: DateService.shared
            )

            // Completion counter
            completionCounter

            // Habit list
            ScrollView {
                LazyVStack(spacing: Theme.Spacing.medium) {
                    ForEach(habits) { habit in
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
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    // Add habit button (only shown for today)
                    if viewModel.isToday {
                        AddHabitView(
                            isAdding: $isAddingHabit,
                            habitName: $habitName,
                            isEditMode: viewModel.editingHabit != nil,
                            onSave: { name in
                                if let editingHabit = viewModel.editingHabit {
                                    viewModel.updateHabit(editingHabit, name: name)
                                    viewModel.editingHabit = nil
                                } else {
                                    handleCreateHabit(name: name)
                                }
                            },
                            onCancel: {
                                viewModel.editingHabit = nil
                            }
                        )
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(.horizontal, Theme.Spacing.standard)
                .padding(.top, Theme.Spacing.medium)
                .padding(.bottom, Theme.Spacing.large)
            }
        }
    }

    // MARK: - Actions

    private func handleCreateHabit(name: String) {
        if habits.count >= Constants.habitSoftLimit {
            pendingHabitName = name
            showLimitWarning = true
        } else {
            viewModel.createHabit(name: name)
        }
    }

    private func proceedWithHabitCreation() {
        viewModel.createHabit(name: pendingHabitName)
        pendingHabitName = ""
    }

    // MARK: - Completion Counter

    private var completionCounter: some View {
        let count = viewModel.completionCount(for: Array(habits))
        return HStack {
            Text("\(count.completed)/\(count.total) completed")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.secondaryText)

            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.standard)
        .padding(.vertical, Theme.Spacing.small)
    }
}

// MARK: - Preview

#Preview {
    HabitListView(context: PersistenceController.preview.container.viewContext)
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
