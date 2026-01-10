import Foundation
import CoreData
import SwiftUI
import Combine

@MainActor
class HabitDetailViewModel: ObservableObject {
    private let context: NSManagedObjectContext
    private let dateService: DateService
    private let habit: Habit

    @Published var selectedMonth: Date
    @Published var calendarDays: [CalendarDay] = []

    init(habit: Habit, context: NSManagedObjectContext, dateService: DateService = .shared) {
        self.habit = habit
        self.context = context
        self.dateService = dateService
        self.selectedMonth = Date()

        generateCalendarDays()
    }

    // MARK: - Narrative Summary

    var narrativeSummary: String {
        let monthCompletions = habit.completionsThisMonth()
        let streakCount = habit.currentStreak
        let habitName = habit.name

        if monthCompletions == 0 {
            return "You haven't completed \(habitName.lowercased()) yet this month. Start today!"
        }

        return "You've \(habitName.lowercased()) for \(monthCompletions) \(monthCompletions == 1 ? "day" : "days") this month. You're currently on a \(streakCount)-day streak!"
    }

    // MARK: - Calendar Generation

    struct CalendarDay: Identifiable {
        let id = UUID()
        let date: Date
        let isCompleted: Bool
        let isInCurrentMonth: Bool
        let isToday: Bool
        let isFuture: Bool
    }

    func generateCalendarDays() {
        let calendar = Calendar.current
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedMonth))!

        let firstWeekday = calendar.component(.weekday, from: monthStart)
        let daysFromPreviousMonth = (firstWeekday - calendar.firstWeekday + 7) % 7

        let startDate = calendar.date(byAdding: .day, value: -daysFromPreviousMonth, to: monthStart)!

        calendarDays = (0..<42).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: startDate) else {
                return nil
            }

            let isInMonth = calendar.isDate(date, equalTo: selectedMonth, toGranularity: .month)
            let isCompleted = habit.isCompleted(on: date)
            let isToday = calendar.isDateInToday(date)
            let isFuture = date > dateService.currentDayKey()

            return CalendarDay(
                date: date,
                isCompleted: isCompleted,
                isInCurrentMonth: isInMonth,
                isToday: isToday,
                isFuture: isFuture
            )
        }
    }

    // MARK: - Month Navigation

    func previousMonth() {
        guard let newDate = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) else {
            return
        }
        selectedMonth = newDate
        generateCalendarDays()
    }

    func nextMonth() {
        let today = Date()
        guard let newDate = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth),
              newDate <= today else {
            return
        }
        selectedMonth = newDate
        generateCalendarDays()
    }

    var canNavigateNext: Bool {
        let today = Date()
        guard let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) else {
            return false
        }
        return nextMonth <= today
    }
}
