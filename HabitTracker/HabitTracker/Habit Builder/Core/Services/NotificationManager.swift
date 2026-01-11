import Foundation
import Combine
import UserNotifications
import CoreData
import UIKit

/// Manages local notifications for daily habit reminders
@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isAuthorized: Bool = false

    private let notificationCenter = UNUserNotificationCenter.current()

    private init() {
        Task {
            await checkAuthorizationStatus()
        }
    }

    // MARK: - Authorization

    /// Requests notification authorization from the user
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted

            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }

    /// Checks the current authorization status
    func checkAuthorizationStatus() async {
        let settings = await notificationCenter.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    // MARK: - Per-Habit Scheduling

    /// Schedules a notification for a specific habit
    func scheduleNotification(for habit: Habit) async {
        guard habit.reminderEnabled,
              let reminderTime = habit.reminderTime else {
            return
        }

        let habitID = habit.id

        let settings = await notificationCenter.notificationSettings()
        guard settings.authorizationStatus == .authorized else { return }

        // Cancel existing notification for this habit
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [habitID.uuidString])

        let content = UNMutableNotificationContent()
        content.title = "Time to \(habit.name)!"
        content.sound = .default
        content.badge = 0

        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: habitID.uuidString, content: content, trigger: trigger)

        try? await notificationCenter.add(request)
    }

    /// Cancels the notification for a specific habit
    func cancelNotification(for habit: Habit) {
        let habitID = habit.id
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [habitID.uuidString])
    }

    /// Cancels all habit notifications
    func cancelAllHabitNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
    }

    /// Reschedules notifications for all habits with reminders enabled
    func rescheduleAllHabitNotifications(habits: [Habit]) async {
        for habit in habits where habit.reminderEnabled {
            await scheduleNotification(for: habit)
        }
    }

    /// Gets the current authorization status
    func getAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await notificationCenter.notificationSettings()
        return settings.authorizationStatus
    }

    /// Opens iOS Settings app
    func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Migration

    /// Migrates from old single notification to new per-habit system
    func migrateFromOldNotificationSystem() async {
        // Cancel old notification
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [Constants.notificationIdentifier])

        // Migrate settings
        if UserDefaults.standard.object(forKey: "notificationsEnabled") != nil {
            let oldEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
            UserDefaults.standard.removeObject(forKey: "notificationsEnabled")
            UserDefaults.standard.set(oldEnabled, forKey: "allNotificationsEnabled")
            print("Migrated notification settings from old system (was: \(oldEnabled))")
        }

        UserDefaults.standard.set(true, forKey: "notificationSystemMigrated")
        print("Notification system migration complete")
    }

    // MARK: - Badge Management

    /// Clears the app badge count
    func clearBadge() {
        Task {
            try? await UNUserNotificationCenter.current().setBadgeCount(0)
        }
    }

    // MARK: - Debug Helpers

    /// Lists all pending notification requests (for debugging)
    func listPendingNotifications() async {
        let requests = await notificationCenter.pendingNotificationRequests()
        print("Pending notifications: \(requests.count)")
        for request in requests {
            print("- \(request.identifier): \(request.content.title)")
            if let trigger = request.trigger as? UNCalendarNotificationTrigger {
                print("  Trigger: \(trigger.dateComponents)")
            }
        }
    }
}
