import Foundation
import Combine
import UserNotifications

/// Manages local notifications for daily habit reminders
@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isAuthorized: Bool = false

    private let notificationCenter = UNUserNotificationCenter.current()

    private init() {
        Task {
            try? await checkAuthorizationStatus()
        }
    }

    // MARK: - Authorization

    /// Requests notification authorization from the user
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted

            if granted {
                await scheduleDailyReminder()
            }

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

    // MARK: - Scheduling

    /// Schedules the daily 10 AM reminder
    func scheduleDailyReminder() async {
        // Cancel existing notifications
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [Constants.notificationIdentifier])

        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = Constants.notificationTitle
        content.body = Constants.notificationBody
        content.sound = .default
        content.badge = 1

        // Create date components for 10 AM
        var dateComponents = DateComponents()
        dateComponents.hour = Constants.notificationHour
        dateComponents.minute = Constants.notificationMinute

        // Create trigger (repeats daily)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

        // Create request
        let request = UNNotificationRequest(
            identifier: Constants.notificationIdentifier,
            content: content,
            trigger: trigger
        )

        // Schedule notification
        do {
            try await notificationCenter.add(request)
            print("Daily reminder scheduled for \(Constants.notificationHour):\(String(format: "%02d", Constants.notificationMinute)) AM")
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }

    /// Cancels the daily reminder
    func cancelDailyReminder() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [Constants.notificationIdentifier])
        print("Daily reminder cancelled")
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
