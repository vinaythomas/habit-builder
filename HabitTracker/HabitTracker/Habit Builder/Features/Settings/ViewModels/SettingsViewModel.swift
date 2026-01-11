import Foundation
import SwiftUI
import CoreData
import Combine

/// ViewModel for managing settings
@MainActor
class SettingsViewModel: ObservableObject {
    @Published var allNotificationsEnabled: Bool
    @Published var showPermissionAlert = false

    private let notificationManager: NotificationManager
    private let context: NSManagedObjectContext?

    init(notificationManager: NotificationManager? = nil, context: NSManagedObjectContext? = nil) {
        // Initialize @Published property wrapper first
        let savedValue = UserDefaults.standard.bool(forKey: "allNotificationsEnabled")
        let hasValue = UserDefaults.standard.object(forKey: "allNotificationsEnabled") != nil

        if hasValue {
            _allNotificationsEnabled = Published(initialValue: savedValue)
        } else {
            // First launch - default to true
            _allNotificationsEnabled = Published(initialValue: true)
            UserDefaults.standard.set(true, forKey: "allNotificationsEnabled")
        }

        // Initialize stored properties (use .shared as fallback inside MainActor context)
        self.notificationManager = notificationManager ?? .shared
        self.context = context
    }

    // MARK: - Public Methods

    func toggleAllNotifications(_ enabled: Bool) {
        allNotificationsEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "allNotificationsEnabled")
        handleAllNotificationsToggle()
    }

    // MARK: - Notification Management

    private func handleAllNotificationsToggle() {
        Task {
            if allNotificationsEnabled {
                let status = await notificationManager.getAuthorizationStatus()
                if status == .denied {
                    await MainActor.run {
                        showPermissionAlert = true
                        allNotificationsEnabled = false
                    }
                } else {
                    await rescheduleAllHabits()
                }
            } else {
                notificationManager.cancelAllHabitNotifications()
            }
        }
    }

    private func rescheduleAllHabits() async {
        guard let context = context else { return }
        let fetchRequest: NSFetchRequest<Habit> = Habit.fetchRequest()
        do {
            let habits = try context.fetch(fetchRequest)
            await notificationManager.rescheduleAllHabitNotifications(habits: habits)
        } catch {
            print("Failed to fetch habits: \(error)")
        }
    }

    // MARK: - App Info

    var appVersion: String {
        Constants.appVersion
    }

    var supportEmail: String {
        Constants.supportEmail
    }

    // MARK: - External Links

    func openPrivacyPolicy() {
        // Commented out for now
    }

    func openTermsOfService() {
        // Commented out for now
    }

    func openSupportEmail() {
        // Commented out for now
    }
}
