import SwiftUI

struct MonthlyCalendarView: View {
    let days: [HabitDetailViewModel.CalendarDay]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)
    private let weekdaySymbols = Calendar.current.shortWeekdaySymbols

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            // Weekday headers
            HStack {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(Theme.Typography.caption2)
                        .foregroundColor(Theme.Colors.secondaryText)
                        .frame(maxWidth: .infinity)
                }
            }

            // Calendar grid
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(days) { day in
                    CalendarDayCell(day: day)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.md)
        .shadow(
            color: Theme.Colors.shadowColor,
            radius: 3,
            x: 0,
            y: 2
        )
    }
}

// MARK: - Calendar Day Cell

private struct CalendarDayCell: View {
    let day: HabitDetailViewModel.CalendarDay

    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(backgroundColor)
                .frame(width: 40, height: 40)

            // Day number
            Text("\(Calendar.current.component(.day, from: day.date))")
                .font(Theme.Typography.footnote)
                .foregroundColor(textColor)

            // Completion dot
            if day.isCompleted {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 6, height: 6)
                    .offset(y: 14)
            }
        }
        .opacity(day.isInCurrentMonth ? 1.0 : 0.3)
    }

    private var backgroundColor: Color {
        if day.isToday {
            return Theme.AccentColors.light
        } else if day.isCompleted {
            return Color.blue.opacity(0.15)
        } else if day.isFuture {
            return Color.clear
        } else {
            return Color.gray.opacity(0.08)
        }
    }

    private var textColor: Color {
        if !day.isInCurrentMonth {
            return Theme.Colors.secondaryText.opacity(0.3)
        } else if day.isFuture {
            return Theme.Colors.secondaryText.opacity(0.4)
        } else {
            return Theme.Colors.primaryText
        }
    }
}
