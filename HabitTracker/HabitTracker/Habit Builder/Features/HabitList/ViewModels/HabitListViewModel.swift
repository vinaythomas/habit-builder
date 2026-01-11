import Foundation
import CoreData
import SwiftUI
import Combine

@MainActor
class HabitListViewModel: ObservableObject {
    private let context: NSManagedObjectContext
    private let dateService: DateService

    @Published var selectedDate: Date
    @Published var editingHabit: Habit?

    init(context: NSManagedObjectContext, dateService: DateService = .shared) {
        self.context = context
        self.dateService = dateService
        self.selectedDate = dateService.currentDayKey()
    }

    // MARK: - Date Operations

    var isToday: Bool {
        dateService.isToday(selectedDate)
    }

    var isPastDate: Bool {
        dateService.isPastDate(selectedDate)
    }

    var canEditDate: Bool {
        !isPastDate
    }

    // MARK: - Boundary Calculations

    /// Returns the earliest date a habit was created, or nil if no habits exist
    func earliestHabitDate(from habits: [Habit]) -> Date? {
        habits
            .map { $0.createdAt }
            .min()
    }

    // MARK: - Habit CRUD Operations

    /// Creates a new habit
    func createHabit(name: String, reminderEnabled: Bool = false, reminderTime: Date? = nil) {
        let habit = Habit(context: context)
        habit.id = UUID()
        habit.name = name
        habit.createdAt = Date()
        habit.sortOrder = 0
        habit.reminderEnabled = reminderEnabled
        habit.reminderTime = reminderTime

        saveContext()

        // Schedule notification if enabled
        if reminderEnabled {
            Task {
                await NotificationManager.shared.scheduleNotification(for: habit)
            }
        }
    }

    /// Updates an existing habit
    func updateHabit(_ habit: Habit, name: String, reminderEnabled: Bool, reminderTime: Date?) {
        habit.name = name
        habit.reminderEnabled = reminderEnabled
        habit.reminderTime = reminderTime

        saveContext()

        // Update notification
        if reminderEnabled {
            Task {
                await NotificationManager.shared.scheduleNotification(for: habit)
            }
        } else {
            NotificationManager.shared.cancelNotification(for: habit)
        }
    }

    /// Deletes a habit and all its logs
    func deleteHabit(_ habit: Habit) {
        // NEW: Cancel notification before deleting
        NotificationManager.shared.cancelNotification(for: habit)

        context.delete(habit)
        saveContext()
    }

    // MARK: - Log Operations

    /// Toggles the completion status of a habit for the selected date
    func toggleCompletion(for habit: Habit) {
        // Prevent editing past dates
        guard canEditDate else { return }

        let normalizedDate = dateService.startOfDay(for: selectedDate)
        let log = fetchOrCreateLog(for: habit, on: normalizedDate)

        // Toggle completion
        log.completed.toggle()

        if log.completed {
            log.completedAt = Date()
        } else {
            log.completedAt = nil
        }

        saveContext()
        objectWillChange.send() // Explicitly notify SwiftUI to update the view
    }

    /// Fetches the log for a specific habit and date
    func fetchLog(for habit: Habit, on date: Date) -> DailyLog? {
        let normalizedDate = dateService.startOfDay(for: date)
        let request = DailyLog.fetchRequest(for: habit, on: normalizedDate)

        do {
            return try context.fetch(request).first
        } catch {
            print("Failed to fetch log: \(error)")
            return nil
        }
    }

    /// Checks if a habit is completed on a specific date
    func isCompleted(_ habit: Habit, on date: Date) -> Bool {
        return fetchLog(for: habit, on: date)?.completed ?? false
    }

    /// Returns the completion count for the selected date
    func completionCount(for habits: [Habit]) -> (completed: Int, total: Int) {
        let completed = habits.filter { isCompleted($0, on: selectedDate) }.count
        return (completed, habits.count)
    }

    // MARK: - Private Helpers

    /// Fetches or creates a log for a specific habit and date
    private func fetchOrCreateLog(for habit: Habit, on date: Date) -> DailyLog {
        let normalizedDate = dateService.startOfDay(for: date)

        // Try to fetch existing log
        if let existingLog = fetchLog(for: habit, on: normalizedDate) {
            return existingLog
        }

        // Create new log
        let newLog = DailyLog(context: context)
        newLog.id = UUID()
        newLog.date = normalizedDate
        newLog.completed = false
        newLog.habit = habit

        return newLog
    }

    /// Saves the Core Data context
    private func saveContext() {
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error)")

            // Log more details in debug
            #if DEBUG
            let nsError = error as NSError
            print("Error details: \(nsError), \(nsError.userInfo)")
            #endif
        }
    }
}
