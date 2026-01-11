import SwiftUI
import CoreData

/// Form for adding or editing a habit with reminder settings
struct HabitFormView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var notificationManager: NotificationManager

    @ObservedObject var habit: Habit
    let isNew: Bool
    let onSave: () -> Void
    let onCancel: () -> Void

    @State private var habitName: String
    @State private var reminderEnabled: Bool
    @State private var reminderTime: Date
    @State private var showPermissionAlert = false
    @State private var isProcessingPermission = false

    @FocusState private var isNameFocused: Bool

    init(
        habit: Habit,
        isNew: Bool = false,
        onSave: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.habit = habit
        self.isNew = isNew
        self.onSave = onSave
        self.onCancel = onCancel

        // Initialize state from habit
        _habitName = State(initialValue: habit.name ?? "")
        _reminderEnabled = State(initialValue: habit.reminderEnabled)

        // Initialize reminder time
        if let savedTime = habit.reminderTime {
            _reminderTime = State(initialValue: savedTime)
        } else {
            // Default to 7 AM
            var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            components.hour = Constants.defaultReminderHour
            components.minute = Constants.defaultReminderMinute
            _reminderTime = State(initialValue: Calendar.current.date(from: components) ?? Date())
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            // Habit Name Field
            HStack(spacing: Theme.Spacing.medium) {
                TextField(isNew ? "New habit name" : "Edit habit name", text: $habitName)
                    .font(Theme.Typography.body)
                    .focused($isNameFocused)
                    .onChange(of: habitName) { oldValue, newValue in
                        if newValue.count > Constants.maxHabitNameLength {
                            habitName = String(newValue.prefix(Constants.maxHabitNameLength))
                            let generator = UINotificationFeedbackGenerator()
                            generator.notificationOccurred(.warning)
                        }
                    }
                    .onSubmit {
                        save()
                    }

                Text("\(habitName.count)/\(Constants.maxHabitNameLength)")
                    .font(Theme.Typography.caption)
                    .foregroundColor(habitName.count >= Constants.maxHabitNameLength ? Theme.Colors.accentOrange : Theme.Colors.secondaryText)
                    .monospacedDigit()
            }

            // Reminder Section
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                Toggle("Enable Reminder", isOn: $reminderEnabled)
                    .font(Theme.Typography.body)
                    .disabled(isProcessingPermission)
                    .onChange(of: reminderEnabled) { oldValue, newValue in
                        handleReminderToggle(enabled: newValue)
                    }

                if reminderEnabled {
                    DatePicker(
                        "Time",
                        selection: $reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                    .font(Theme.Typography.body)
                    .datePickerStyle(.compact)
                }
            }

            // Action Buttons
            HStack(spacing: Theme.Spacing.medium) {
                Button(action: save) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(canSave ? Theme.Colors.accentOrange : Theme.Colors.disabledGray)
                }
                .disabled(!canSave)

                Button(action: cancel) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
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
            if isNew {
                isNameFocused = true
            }
        }
        .alert("Notifications Disabled", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                notificationManager.openSettings()
            }
            Button("Cancel", role: .cancel) {
                reminderEnabled = false
            }
        } message: {
            Text("Enable notifications in Settings to use reminders.")
        }
    }

    // MARK: - Computed Properties

    private var canSave: Bool {
        !habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Actions

    private func handleReminderToggle(enabled: Bool) {
        guard enabled else {
            // User disabled reminder - just clear it
            habit.reminderTime = nil
            Task {
                notificationManager.cancelNotification(for: habit)
            }
            return
        }

        // User enabled reminder - check permission
        isProcessingPermission = true
        Task {
            let status = await notificationManager.getAuthorizationStatus()

            switch status {
            case .notDetermined:
                // First time - request permission
                let granted = await notificationManager.requestAuthorization()
                if granted {
                    habit.reminderTime = reminderTime
                } else {
                    await MainActor.run {
                        reminderEnabled = false
                        showPermissionAlert = true
                    }
                }

            case .authorized:
                // Already authorized
                habit.reminderTime = reminderTime

            case .denied, .provisional, .ephemeral:
                // User denied or limited - show alert
                await MainActor.run {
                    reminderEnabled = false
                    showPermissionAlert = true
                }

            @unknown default:
                await MainActor.run {
                    reminderEnabled = false
                }
            }

            await MainActor.run {
                isProcessingPermission = false
            }
        }
    }

    private func save() {
        let trimmed = habitName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        habit.name = trimmed
        habit.reminderEnabled = reminderEnabled
        habit.reminderTime = reminderEnabled ? reminderTime : nil

        // Schedule or cancel notification
        Task {
            if habit.reminderEnabled {
                await notificationManager.scheduleNotification(for: habit)
            } else {
                notificationManager.cancelNotification(for: habit)
            }
        }

        onSave()
    }

    private func cancel() {
        onCancel()
    }
}

// MARK: - Preview

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let habit = Habit(context: context)
    habit.id = UUID()
    habit.name = "Walk 10k steps"
    habit.createdAt = Date()
    habit.reminderEnabled = false

    return HabitFormView(
        habit: habit,
        isNew: true,
        onSave: {},
        onCancel: {}
    )
    .environmentObject(NotificationManager.shared)
    .padding()
    .background(Theme.Colors.appBackground)
}
