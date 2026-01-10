import Foundation

/// Service for handling date operations and timezone management
class DateService {
    static let shared = DateService()

    private let calendar: Calendar

    private init() {
        var cal = Calendar.current
        cal.timeZone = TimeZone.current // Use device timezone
        self.calendar = cal
    }

    // MARK: - Date Normalization

    /// Returns the start of day (midnight) for the given date
    func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    /// Returns the current day normalized to midnight
    func currentDayKey() -> Date {
        startOfDay(for: Date())
    }

    // MARK: - Date Comparisons

    /// Checks if the given date is today
    func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }

    /// Checks if the given date is in the future (after today)
    func isFutureDate(_ date: Date) -> Bool {
        date > startOfDay(for: Date())
    }

    /// Checks if the given date is in the past (before today)
    func isPastDate(_ date: Date) -> Bool {
        date < startOfDay(for: Date())
    }

    // MARK: - Date Arithmetic

    /// Returns the date by adding the specified number of days
    func date(byAdding days: Int, to date: Date) -> Date? {
        calendar.date(byAdding: .day, value: days, to: date)
    }

    /// Returns the number of days between two dates
    func daysBetween(_ startDate: Date, _ endDate: Date) -> Int {
        let start = startOfDay(for: startDate)
        let end = startOfDay(for: endDate)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    // MARK: - Formatting

    /// Returns a formatted date string for display
    func displayString(for date: Date, includeYear: Bool = false) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = includeYear ? .medium : .medium
        formatter.timeStyle = .none
        formatter.doesRelativeDateFormatting = false
        return formatter.string(from: date)
    }
}
