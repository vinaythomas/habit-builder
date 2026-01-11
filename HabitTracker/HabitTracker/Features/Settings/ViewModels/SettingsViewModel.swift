import Foundation
import SwiftUI
import CoreData

/// ViewModel for managing settings
@MainActor
class SettingsViewModel: ObservableObject {
    @Published var allNotificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(allNotificationsEnabled, forKey: "allNotificationsEnabled")
            handleAllNotificationsToggle()
        }
    }

    @Published var showPermissionAlert = false

    private let notificationManager: NotificationManager
    private let context: NSManagedObjectContext?

    init(notificationManager: NotificationManager = .shared, context: NSManagedObjectContext? = nil) {
        self.notificationManager = notificationManager
        self.context = context

        // Initialize master toggle (default true)
        if UserDefaults.standard.object(forKey: "allNotificationsEnabled") == nil {
            UserDefaults.standard.set(true, forKey: "allNotificationsEnabled")
            self.allNotificationsEnabled = true
        } else {
            self.allNotificationsEnabled = UserDefaults.standard.bool(forKey: "allNotificationsEnabled")
        }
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
        if let url = URL(string: Constants.privacyPolicyURL) {
            UIApplication.shared.open(url)
        }
    }

    func openTermsOfService() {
        if let url = URL(string: Constants.termsOfServiceURL) {
            UIApplication.shared.open(url)
        }
    }

    func openSupportEmail() {
        if let url = URL(string: "mailto:\(Constants.supportEmail)") {
            UIApplication.shared.open(url)
        }
    }
}
