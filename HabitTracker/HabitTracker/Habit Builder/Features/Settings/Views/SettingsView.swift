import SwiftUI
import Combine

/// Settings screen with notification toggle and about section
struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            // Notifications Section
            Section {
                Toggle("Daily Reminder", isOn: $viewModel.notificationsEnabled)

                if viewModel.notificationsEnabled {
                    Text("You'll receive a reminder at \(Constants.notificationHour):00 AM every day.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
            } header: {
                Text("Notifications")
            } footer: {
                Text("Enable notifications to get a daily reminder to complete your habits.")
            }

            // About Section
            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text(viewModel.appVersion)
                        .foregroundColor(Theme.Colors.secondaryText)
                }

                Button {
                    viewModel.openPrivacyPolicy()
                } label: {
                    HStack {
                        Text("Privacy Policy")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }

                Button {
                    viewModel.openTermsOfService()
                } label: {
                    HStack {
                        Text("Terms of Service")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }

                Button {
                    viewModel.openSupportEmail()
                } label: {
                    HStack {
                        Text("Support")
                        Spacer()
                        Text(viewModel.supportEmail)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }
            } header: {
                Text("About")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SettingsView()
    }
}
