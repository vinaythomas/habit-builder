import SwiftUI
import CoreData

struct HabitDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: HabitDetailViewModel

    private let habit: Habit

    init(habit: Habit, context: NSManagedObjectContext) {
        self.habit = habit
        _viewModel = StateObject(wrappedValue: HabitDetailViewModel(
            habit: habit,
            context: context
        ))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // Narrative summary
                narrativeSummaryCard

                // Calendar section
                calendarSection

                Spacer(minLength: Theme.Spacing.xl)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, Theme.Spacing.md)
        }
        .background(Theme.Colors.appBackground.ignoresSafeArea())
        .navigationTitle("\(habit.name) Journey")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Narrative Summary Card

    private var narrativeSummaryCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Your Progress")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.Colors.primaryText)

            Text(viewModel.narrativeSummary)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.secondaryText)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.md)
        .shadow(
            color: Theme.Colors.shadowColor,
            radius: 3,
            x: 0,
            y: 2
        )
    }

    // MARK: - Calendar Section

    private var calendarSection: some View {
        VStack(spacing: Theme.Spacing.md) {
            // Month navigation
            HStack {
                Button(action: viewModel.previousMonth) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.AccentColors.primary)
                        .frame(width: 44, height: 44)
                }

                Spacer()

                Text(monthYearString)
                    .font(Theme.Typography.title2)
                    .foregroundColor(Theme.Colors.primaryText)

                Spacer()

                Button(action: viewModel.nextMonth) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.AccentColors.primary)
                        .frame(width: 44, height: 44)
                }
                .disabled(!viewModel.canNavigateNext)
                .opacity(viewModel.canNavigateNext ? 1.0 : 0.3)
            }

            // Calendar grid
            MonthlyCalendarView(days: viewModel.calendarDays)
        }
    }

    // MARK: - Helpers

    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: viewModel.selectedMonth)
    }
}
