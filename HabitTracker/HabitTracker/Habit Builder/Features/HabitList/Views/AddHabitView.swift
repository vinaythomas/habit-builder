import SwiftUI
import Combine


/// Inline view for adding or editing a habit
struct AddHabitView: View {
    @EnvironmentObject private var notificationManager: NotificationManager

    @Binding var isAdding: Bool
    @Binding var habitName: String
    let isEditMode: Bool
    let onSave: (String, Bool, Date?) -> Void
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool
    @State private var isPressedSave = false
    @State private var isPressedCancel = false
    @State private var isPressedAdd = false
    @State private var borderOpacity: Double = 0.3

    // Reminder state
    @State private var reminderEnabled: Bool
    @State private var reminderTime: Date
    @State private var showPermissionAlert = false
    @State private var isProcessingPermission = false

    init(
        isAdding: Binding<Bool>,
        habitName: Binding<String>,
        isEditMode: Bool = false,
        initialReminderEnabled: Bool = false,
        initialReminderTime: Date? = nil,
        onSave: @escaping (String, Bool, Date?) -> Void,
        onCancel: @escaping () -> Void = {}
    ) {
        self._isAdding = isAdding
        self._habitName = habitName
        self.isEditMode = isEditMode
        self.onSave = onSave
        self.onCancel = onCancel

        // Initialize reminder state from parameters
        _reminderEnabled = State(initialValue: initialReminderEnabled)

        if let time = initialReminderTime {
            _reminderTime = State(initialValue: time)
        } else {
            var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            components.hour = Constants.defaultReminderHour
            components.minute = Constants.defaultReminderMinute
            _reminderTime = State(initialValue: Calendar.current.date(from: components) ?? Date())
        }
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
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            // Name input section
            HStack(spacing: Theme.Spacing.sm) {
                // Text field
                TextField(isEditMode ? "Edit habit name" : "New habit name", text: $habitName)
                    .font(Theme.Typography.body)
                    .focused($isFocused)
                    .onChange(of: habitName) { oldValue, newValue in
                        // Enforce character limit
                        if newValue.count > Constants.maxHabitNameLength {
                            habitName = String(newValue.prefix(Constants.maxHabitNameLength))
                        }
                    }
                    .onSubmit {
                        saveHabit()
                    }

                // Character count
                Text("\(habitName.count)/\(Constants.maxHabitNameLength)")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(habitName.count >= Constants.maxHabitNameLength ? Theme.AccentColors.primary : Theme.Colors.secondaryText)
                    .monospacedDigit()
            }

            // Reminder Section
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Divider()
                    .padding(.vertical, Theme.Spacing.xs)

                Toggle("Enable Reminder", isOn: $reminderEnabled)
                    .font(Theme.Typography.body)
                    .disabled(isProcessingPermission)
                    .onChange(of: reminderEnabled) { oldValue, newValue in
                        handleReminderToggle(enabled: newValue)
                    }

                if reminderEnabled {
                    DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .font(Theme.Typography.body)
                        .datePickerStyle(.compact)
                }
            }

            // Action buttons
            HStack(spacing: Theme.Spacing.sm) {
                // Save button with press animation
                Button(action: saveHabit) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(canSave ? Theme.AccentColors.primary : Theme.Colors.disabledGray)
                        .frame(width: 44, height: 44)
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
                        .frame(width: 44, height: 44)
                }
                .scaleEffect(isPressedCancel ? 0.92 : 1.0)
                .animation(Theme.Animations.quickFeedback, value: isPressedCancel)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in isPressedCancel = true }
                        .onEnded { _ in isPressedCancel = false }
                )
            }
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.md)
        .shadow(
            color: Theme.Colors.shadowColor,
            radius: Constants.shadowRadius,
            x: 0,
            y: 1
        )
        .alert("Notifications Disabled", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                notificationManager.openSettings()
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Enable notifications in Settings to use reminders.")
        }
        .onAppear {
            isFocused = true
        }
    }

    private var addButtonView: some View {
        Button(action: startAdding) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                Text("Add Habit")
                    .font(Theme.Typography.bodyMedium)
            }
            .foregroundColor(Theme.AccentColors.primary)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.Colors.cardBackground.opacity(0.5))
        .cornerRadius(Theme.CornerRadius.md)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                .foregroundColor(Theme.AccentColors.primary.opacity(borderOpacity))
        )
        .scaleEffect(isPressedAdd ? 0.98 : 1.0)
        .animation(Theme.Animations.quickFeedback, value: isPressedAdd)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressedAdd = true }
                .onEnded { _ in isPressedAdd = false }
        )
        .onAppear {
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
            onSave(trimmed, reminderEnabled, reminderEnabled ? reminderTime : nil)
            cancel()
        }
    }

    private func cancel() {
        isAdding = false
        habitName = ""
        reminderEnabled = false
        isFocused = false
        onCancel()
    }

    private func handleReminderToggle(enabled: Bool) {
        guard enabled else { return }

        isProcessingPermission = true
        Task {
            let status = await notificationManager.getAuthorizationStatus()

            switch status {
            case .notDetermined:
                let granted = await notificationManager.requestAuthorization()
                if !granted {
                    await MainActor.run {
                        reminderEnabled = false
                        showPermissionAlert = true
                    }
                }
            case .denied, .provisional, .ephemeral:
                await MainActor.run {
                    reminderEnabled = false
                    showPermissionAlert = true
                }
            case .authorized:
                break
            @unknown default:
                await MainActor.run { reminderEnabled = false }
            }

            await MainActor.run { isProcessingPermission = false }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        AddHabitView(
            isAdding: .constant(false),
            habitName: .constant(""),
            onSave: { name, enabled, time in
                print("Save: \(name), reminder: \(enabled)")
            }
        )
        .environmentObject(NotificationManager.shared)

        AddHabitView(
            isAdding: .constant(true),
            habitName: .constant("Walk 10k steps"),
            onSave: { name, enabled, time in
                print("Save: \(name), reminder: \(enabled)")
            }
        )
        .environmentObject(NotificationManager.shared)

        AddHabitView(
            isAdding: .constant(true),
            habitName: .constant("This is a very long habit name that approaches the character limit"),
            isEditMode: true,
            initialReminderEnabled: true,
            onSave: { name, enabled, time in
                print("Save: \(name), reminder: \(enabled)")
            }
        )
        .environmentObject(NotificationManager.shared)
    }
    .padding()
    .background(Theme.Colors.appBackground)
}
