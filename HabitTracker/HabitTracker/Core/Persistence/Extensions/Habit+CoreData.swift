import Foundation
import CoreData

@objc(Habit)
public class Habit: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var createdAt: Date
    @NSManaged public var sortOrder: Int16
    @NSManaged public var logs: NSSet?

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
