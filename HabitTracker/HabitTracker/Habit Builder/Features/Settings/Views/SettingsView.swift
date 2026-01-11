import SwiftUI
import CoreData

/// Settings screen with notification toggle and about section
struct SettingsView: View {
    @StateObject private var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    init() {
        _viewModel = StateObject(wrappedValue: SettingsViewModel(
            context: PersistenceController.shared.container.viewContext
        ))
    }

    var body: some View {
        Form {
            // Notifications Section
            Section {
                Toggle("All Notifications", isOn: Binding(
                    get: { viewModel.allNotificationsEnabled },
                    set: { viewModel.toggleAllNotifications($0) }
                ))

                if viewModel.allNotificationsEnabled {
                    Text("Individual habit reminders can be set when adding or editing habits.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                } else {
                    Text("Notification reminders are disabled for all habits.")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
            } header: {
                Text("Notifications")
            } footer: {
                Text("Master switch to enable or disable all habit reminder notifications.")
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
        .alert("Notifications Disabled", isPresented: $viewModel.showPermissionAlert) {
            Button("Open Settings") {
                NotificationManager.shared.openSettings()
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Enable notifications in Settings to use reminders.")
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SettingsView()
    }
}
