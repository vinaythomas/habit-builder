import SwiftUI

/// Date navigation component with left/right arrows and date display
struct DateNavigationView: View {
    @Binding var selectedDate: Date
    let dateService: DateService

    private var isToday: Bool {
        dateService.isToday(selectedDate)
    }

    private var canGoForward: Bool {
        !isToday
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.standard) {
            // Back button (always enabled for past dates)
            Button(action: goToPreviousDay) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(Theme.Colors.accentOrange)
                    .frame(width: 44, height: 44)
            }

            Spacer()

            // Date display with tap to return to today
            VStack(spacing: 4) {
                Text(dateTitle)
                    .font(Theme.Typography.title)
                    .foregroundColor(Theme.Colors.primaryText)

                Text(dateSubtitle)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if !isToday {
                    goToToday()
                }
            }

            Spacer()

            // Forward button (disabled if today)
            Button(action: goToNextDay) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(canGoForward ? Theme.Colors.accentOrange : Theme.Colors.disabledGray)
                    .frame(width: 44, height: 44)
            }
            .disabled(!canGoForward)
        }
        .padding(.horizontal, Theme.Spacing.standard)
        .padding(.vertical, Theme.Spacing.medium)
    }

    // MARK: - Computed Properties

    private var dateTitle: String {
        if isToday {
            return "Today's Habits"
        } else {
            return "Habits"
        }
    }

    private var dateSubtitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: selectedDate)
    }

    // MARK: - Actions

    private func goToPreviousDay() {
        if let previousDay = dateService.date(byAdding: -1, to: selectedDate) {
            selectedDate = previousDay
        }
    }

    private func goToNextDay() {
        if canGoForward, let nextDay = dateService.date(byAdding: 1, to: selectedDate) {
            selectedDate = nextDay
        }
    }

    private func goToToday() {
        withAnimation {
            selectedDate = dateService.currentDayKey()
        }
    }
}

// MARK: - Preview

#Preview {
    VStack {
        DateNavigationView(
            selectedDate: .constant(Date()),
            dateService: DateService.shared
        )

        DateNavigationView(
            selectedDate: .constant(Date().addingTimeInterval(-86400)),
            dateService: DateService.shared
        )
    }
    .background(Theme.Colors.appBackground)
}
