import SwiftUI
import Combine

/// Date navigation component with left/right arrows and date display
struct DateNavigationView: View {
    @Binding var selectedDate: Date
    let dateService: DateService
    let earliestAllowedDate: Date?

    @State private var isPressedBack = false
    @State private var isPressedForward = false

    private var isToday: Bool {
        dateService.isToday(selectedDate)
    }

    private var canGoForward: Bool {
        !isToday
    }

    private var canGoBack: Bool {
        guard let earliest = earliestAllowedDate else {
            // No habits exist, allow backward navigation
            return true
        }

        // Can go back if selected date is after earliest habit creation
        return selectedDate > earliest
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Back button with press animation
            Button(action: goToPreviousDay) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(canGoBack ? Theme.AccentColors.primary : Theme.Colors.disabledGray)
                    .frame(width: 44, height: 44)
            }
            .scaleEffect(isPressedBack ? 0.95 : 1.0)
            .opacity(isPressedBack ? 0.7 : 1.0)
            .animation(Theme.Animations.quickFeedback, value: isPressedBack)
            .disabled(!canGoBack)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in isPressedBack = true }
                    .onEnded { _ in isPressedBack = false }
            )

            Spacer()

            // Date display with larger tap area
            VStack(spacing: 4) {
                Text(dateTitle)
                    .font(Theme.Typography.title) // 22pt semibold rounded
                    .foregroundColor(Theme.Colors.primaryText)

                Text(dateSubtitle)
                    .font(Theme.Typography.caption) // 12pt
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            .frame(minWidth: 80, minHeight: 44) // Larger tap target
            .contentShape(Rectangle())
            .onTapGesture {
                if !isToday {
                    goToToday()
                }
            }

            Spacer()

            // Forward button with press animation
            Button(action: goToNextDay) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(canGoForward ? Theme.AccentColors.primary : Theme.Colors.disabledGray)
                    .frame(width: 44, height: 44)
            }
            .scaleEffect(isPressedForward ? 0.95 : 1.0)
            .opacity(isPressedForward ? 0.7 : 1.0)
            .animation(Theme.Animations.quickFeedback, value: isPressedForward)
            .disabled(!canGoForward)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in isPressedForward = true }
                    .onEnded { _ in isPressedForward = false }
            )
        }
        .padding(.horizontal, Theme.Spacing.lg) // 20px
        .padding(.vertical, Theme.Spacing.md) // 16px
        .background(Theme.Backgrounds.dateNavBackground) // Subtle background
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
        if canGoBack, let previousDay = dateService.date(byAdding: -1, to: selectedDate) {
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
            dateService: DateService.shared,
            earliestAllowedDate: nil
        )

        DateNavigationView(
            selectedDate: .constant(Date().addingTimeInterval(-86400)),
            dateService: DateService.shared,
            earliestAllowedDate: Date().addingTimeInterval(-86400 * 7)
        )
    }
    .background(Theme.Colors.appBackground)
}
