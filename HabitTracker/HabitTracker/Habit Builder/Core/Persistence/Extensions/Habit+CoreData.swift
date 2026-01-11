import Foundation
import CoreData

@objc(Habit)
public class Habit: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var createdAt: Date
    @NSManaged public var sortOrder: Int16
    @NSManaged public var logs: NSSet?
    @NSManaged public var reminderEnabled: Bool
    @NSManaged public var reminderTime: Date?

    // MARK: - Convenience Methods

    /// Returns logs as a typed array
    var logsArray: [DailyLog] {
        let set = logs as? Set<DailyLog> ?? []
        return set.sorted { $0.date < $1.date }
    }

    /// Gets the log for a specific date, if it exists
    func log(for date: Date) -> DailyLog? {
        logsArray.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    /// Checks if the habit is completed for a specific date
    func isCompleted(on date: Date) -> Bool {
        log(for: date)?.completed ?? false
    }

    // MARK: - Streak Calculations

    /// Returns the current streak for this habit (consecutive days completed up to today)
    var currentStreak: Int {
        let today = DateService.shared.currentDayKey()
        let completedLogs = logsArray.filter { $0.completed }

        guard !completedLogs.isEmpty else { return 0 }

        // Check if today or yesterday is completed (streak must be active)
        let todayCompleted = completedLogs.contains { Calendar.current.isDate($0.date, inSameDayAs: today) }
        let yesterdayDate = DateService.shared.date(byAdding: -1, to: today) ?? today
        let yesterdayCompleted = completedLogs.contains { Calendar.current.isDate($0.date, inSameDayAs: yesterdayDate) }

        guard todayCompleted || yesterdayCompleted else { return 0 }

        // Count backwards from the most recent completion
        var streak = 0
        var currentDate = todayCompleted ? today : yesterdayDate

        while true {
            let hasLog = completedLogs.contains { Calendar.current.isDate($0.date, inSameDayAs: currentDate) }
            guard hasLog else { break }

            streak += 1

            guard let previousDate = DateService.shared.date(byAdding: -1, to: currentDate) else { break }
            guard previousDate >= DateService.shared.startOfDay(for: createdAt) else { break }

            currentDate = previousDate
        }

        return streak
    }

    /// Returns true if this habit is newly created (created today with no completions)
    var isNewHabit: Bool {
        let today = DateService.shared.currentDayKey()
        let createdToday = Calendar.current.isDate(createdAt, inSameDayAs: today)
        let hasCompletions = logsArray.contains { $0.completed }
        return createdToday && !hasCompletions
    }

    /// Returns the count of completions this month
    func completionsThisMonth(for date: Date = Date()) -> Int {
        let calendar = Calendar.current
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        let monthEnd = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: monthStart)!

        return logsArray.filter { log in
            log.completed && log.date >= monthStart && log.date <= monthEnd
        }.count
    }
}

// MARK: - Fetch Request

extension Habit {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Habit> {
        return NSFetchRequest<Habit>(entityName: "Habit")
    }

    /// Fetch request sorted by creation date
    static func sortedFetchRequest() -> NSFetchRequest<Habit> {
        let request = fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Habit.createdAt, ascending: true)]
        return request
    }
}

// MARK: - Relationship Management

extension Habit {
    @objc(addLogsObject:)
    @NSManaged public func addToLogs(_ value: DailyLog)

    @objc(removeLogsObject:)
    @NSManaged public func removeFromLogs(_ value: DailyLog)

    @objc(addLogs:)
    @NSManaged public func addToLogs(_ values: NSSet)

    @objc(removeLogs:)
    @NSManaged public func removeFromLogs(_ values: NSSet)
}
