import Foundation

/// App-wide constants
enum Constants {
    // MARK: - Habit Configuration
    static let maxHabitNameLength = 60
    static let softHabitLimit = 20 // Recommended max for good UX

    // MARK: - Notification Configuration
    static let notificationIdentifier = "daily-habit-reminder"
    static let notificationHour = 10
    static let notificationMinute = 0
    static let notificationTitle = "Daily Habit Check-in"
    static let notificationBody = "Time to complete your habits for today!"

    // MARK: - UI Configuration
    static let cardCornerRadius: CGFloat = 12
    static let cardPadding: CGFloat = 16
    static let elementSpacing: CGFloat = 16
    static let checkboxSize: CGFloat = 44
    static let shadowRadius: CGFloat = 2
    static let shadowOpacity: Double = 0.05

    // MARK: - App Info
    static let appVersion = "1.0.0"
    static let supportEmail = "support@habittracker.com"
    static let privacyPolicyURL = "https://habittracker.com/privacy"
    static let termsOfServiceURL = "https://habittracker.com/terms"
}
