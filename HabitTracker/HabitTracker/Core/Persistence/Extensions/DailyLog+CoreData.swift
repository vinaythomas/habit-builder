import Foundation
import CoreData

@objc(DailyLog)
public class DailyLog: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID
    @NSManaged public var date: Date
    @NSManaged public var completed: Bool
    @NSManaged public var completedAt: Date?
    @NSManaged public var habit: Habit?

    // MARK: - Convenience Properties

    /// Returns a formatted date string for display
    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    /// Returns whether this log is for today
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    /// Returns whether this log is for a past date
    var isPast: Bool {
        date < Calendar.current.startOfDay(for: Date())
    }
}

// MARK: - Fetch Request

extension DailyLog {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<DailyLog> {
        return NSFetchRequest<DailyLog>(entityName: "DailyLog")
    }

    /// Fetch request for a specific habit and date
    static func fetchRequest(for habit: Habit, on date: Date) -> NSFetchRequest<DailyLog> {
        let request = fetchRequest()
        let normalizedDate = Calendar.current.startOfDay(for: date)
        request.predicate = NSPredicate(
            format: "habit == %@ AND date == %@",
            habit,
            normalizedDate as NSDate
        )
        request.fetchLimit = 1
        return request
    }

    /// Fetch request for all logs on a specific date
    static func fetchRequest(for date: Date) -> NSFetchRequest<DailyLog> {
        let request = fetchRequest()
        let normalizedDate = Calendar.current.startOfDay(for: date)
        request.predicate = NSPredicate(format: "date == %@", normalizedDate as NSDate)
        return request
    }
}
