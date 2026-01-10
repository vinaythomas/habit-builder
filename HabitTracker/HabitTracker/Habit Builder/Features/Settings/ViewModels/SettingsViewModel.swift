import Foundation
import SwiftUI
import Combine


/// ViewModel for managing settings
@MainActor
class SettingsViewModel: ObservableObject {
    @Published var notificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled")
            handleNotificationToggle()
        }
    }

    private let notificationManager: NotificationManager

    init(notificationManager: NotificationManager = .shared) {
        self.notificationManager = notificationManager
        self.notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
    }

    // MARK: - Notification Management

    private func handleNotificationToggle() {
        Task {
            if notificationsEnabled {
                let granted = await notificationManager.requestAuthorization()
                if !granted {
                    // User denied permission, revert toggle
                    await MainActor.run {
                        notificationsEnabled = false
                    }
                }
            } else {
                notificationManager.cancelDailyReminder()
            }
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
     //   if let url = URL(string: Constants.privacyPolicyURL) {
         //   UIApplication.shared.open(url)
 //       }
    }

   func openTermsOfService() {
       // if let url = URL(string: Constants.termsOfServiceURL) {
         //   UIApplication.shared.open(url)
    //    }
    }

    func openSupportEmail() {
       // if let url = URL(string: "mailto:\(Constants.supportEmail)") {
         //   UIApplication.shared.open(url)
  //      }
    }
}
