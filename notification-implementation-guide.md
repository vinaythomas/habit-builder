# Claude Code Implementation Guide: Per-Habit Notification System

## Context
This guide replaces the existing single 10 AM notification system with a per-habit reminder system. Each habit can have its own optional reminder at a custom time.

---

## Summary of Changes

### What to Remove:
- ❌ Single daily notification at 10 AM
- ❌ Simple ON/OFF toggle in Settings (no per-habit control)
- ❌ Fixed notification time

### What to Add:
- ✅ Per-habit reminder toggle + time picker
- ✅ Optional reminder for each habit (default OFF)
- ✅ Custom time selection per habit
- ✅ Master "All Notifications" toggle in Settings
- ✅ Notification permission handling
- ✅ Soft limit warning at 10 habits

---

## 1. Data Model Updates

### Current Habit Model:
```swift
struct Habit {
    let id: UUID
    var name: String
    var createdDate: Date
    var completions: [Date]
    
    // Computed properties for streaks
    var currentStreak: Int { ... }
    var isNew: Bool { ... }
}
```

### Updated Habit Model:
```swift
struct Habit {
    let id: UUID
    var name: String
    var createdDate: Date
    var completions: [Date]
    
    // NEW: Notification fields
    var reminderEnabled: Bool = false
    var reminderTime: Date? = nil  // Only stores time component
    
    // Computed properties for streaks
    var currentStreak: Int { ... }
    var isNew: Bool { ... }
}
```

### Storage:
If using CoreData, add these attributes:
- `reminderEnabled`: Boolean, default false
- `reminderTime`: Date (optional/nullable)

If using Codable + UserDefaults/FileManager, update struct accordingly.

---

## 2. Remove Existing Notification System

### Files/Code to Remove or Modify:

**Remove:**
```swift
// Old code that schedules single 10 AM notification
func scheduleDaily10AMNotification() {
    let content = UNMutableNotificationContent()
    content.title = "Time to log today's habits"
    content.sound = .default
    
    var dateComponents = DateComponents()
    dateComponents.hour = 10
    dateComponents.minute = 0
    
    let trigger = UNCalendarNotificationTrigger(
        dateMatching: dateComponents,
        repeats: true
    )
    
    let request = UNNotificationRequest(
        identifier: "daily-reminder",
        content: content,
        trigger: trigger
    )
    
    UNUserNotificationCenter.current().add(request)
}
```

**Remove:**
```swift
// Old Settings view with single toggle
Toggle("Daily Reminder", isOn: $notificationsEnabled)
    .onChange(of: notificationsEnabled) { enabled in
        if enabled {
            scheduleDaily10AMNotification()
        } else {
            cancelDaily10AMNotification()
        }
    }
```

**Replace with new system (detailed below).**

---

## 3. Notification Permission Request

### Create Notification Manager (Recommended):

```swift
class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    // Request permission when user enables first reminder
    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    // Check current permission status
    func checkPermissionStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        UNUserNotificationCenter.current()
            .getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus)
            }
        }
    }
    
    // Schedule notification for a habit
    func scheduleNotification(for habit: Habit) {
        guard habit.reminderEnabled,
              let time = habit.reminderTime else {
            return
        }
        
        // Remove old notification if exists
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [habit.id.uuidString])
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Time to \(habit.name.lowercased())"
        content.sound = .default
        content.badge = 0
        
        // Extract time components
        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: time
        )
        
        // Create daily repeating trigger
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: true
        )
        
        // Create request
        let request = UNNotificationRequest(
            identifier: habit.id.uuidString,
            content: content,
            trigger: trigger
        )
        
        // Schedule
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }
    
    // Cancel notification for a habit
    func cancelNotification(for habit: Habit) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [habit.id.uuidString])
    }
    
    // Cancel all notifications
    func cancelAllNotifications() {
        UNUserNotificationCenter.current()
            .removeAllPendingNotificationRequests()
    }
    
    // Count pending notifications (for 64 limit check)
    func countPendingNotifications(completion: @escaping (Int) -> Void) {
        UNUserNotificationCenter.current()
            .getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests.count)
            }
        }
    }
}
```

---

## 4. Update Add/Edit Habit Screen

### Add Reminder UI to Habit Form:

```swift
struct HabitFormView: View {
    @Binding var habit: Habit
    @State private var reminderTime = Date()
    @State private var showPermissionAlert = false
    
    var body: some View {
        Form {
            Section("Habit Details") {
                TextField("Habit name", text: $habit.name)
            }
            
            Section("Reminder") {
                Toggle("Enable Reminder", isOn: $habit.reminderEnabled)
                    .onChange(of: habit.reminderEnabled) { enabled in
                        if enabled {
                            handleReminderEnabled()
                        } else {
                            habit.reminderTime = nil
                            NotificationManager.shared.cancelNotification(for: habit)
                        }
                    }
                
                if habit.reminderEnabled {
                    DatePicker(
                        "Time",
                        selection: $reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                    .onChange(of: reminderTime) { newTime in
                        habit.reminderTime = newTime
                    }
                }
            }
        }
        .onAppear {
            if let savedTime = habit.reminderTime {
                reminderTime = savedTime
            } else {
                // Default to 7 AM
                var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                components.hour = 7
                components.minute = 0
                reminderTime = Calendar.current.date(from: components) ?? Date()
            }
        }
        .alert("Notifications Disabled", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {
                habit.reminderEnabled = false
            }
        } message: {
            Text("Enable notifications in Settings to use reminders.")
        }
    }
    
    private func handleReminderEnabled() {
        NotificationManager.shared.checkPermissionStatus { status in
            switch status {
            case .notDetermined:
                // First time - request permission
                NotificationManager.shared.requestPermission { granted in
                    if granted {
                        habit.reminderTime = reminderTime
                        NotificationManager.shared.scheduleNotification(for: habit)
                    } else {
                        habit.reminderEnabled = false
                        showPermissionAlert = true
                    }
                }
            case .authorized:
                // Already authorized - just schedule
                habit.reminderTime = reminderTime
                NotificationManager.shared.scheduleNotification(for: habit)
            case .denied:
                // User previously denied - show alert
                habit.reminderEnabled = false
                showPermissionAlert = true
            default:
                habit.reminderEnabled = false
            }
        }
    }
}
```

---

## 5. Update Settings Screen

### Replace Old Toggle with New Master Toggle:

```swift
struct SettingsView: View {
    @AppStorage("allNotificationsEnabled") private var allNotificationsEnabled = true
    @State private var showPermissionAlert = false
    
    var body: some View {
        Form {
            Section("Notifications") {
                Toggle("All Notifications", isOn: $allNotificationsEnabled)
                    .onChange(of: allNotificationsEnabled) { enabled in
                        handleMasterToggle(enabled: enabled)
                    }
                
                Text("Controls all habit reminders")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                Link("Privacy Policy", destination: URL(string: "https://yourapp.com/privacy")!)
                Link("Terms of Service", destination: URL(string: "https://yourapp.com/terms")!)
                Link("Support", destination: URL(string: "mailto:support@yourapp.com")!)
            }
        }
        .navigationTitle("Settings")
        .alert("Notifications Disabled", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Enable notifications in Settings to use reminders.")
        }
    }
    
    private func handleMasterToggle(enabled: Bool) {
        if enabled {
            // Check if we have permission
            NotificationManager.shared.checkPermissionStatus { status in
                if status == .denied {
                    showPermissionAlert = true
                    allNotificationsEnabled = false
                } else {
                    // Re-schedule all habit notifications that have reminders enabled
                    rescheduleAllHabitNotifications()
                }
            }
        } else {
            // Cancel all notifications
            NotificationManager.shared.cancelAllNotifications()
        }
    }
    
    private func rescheduleAllHabitNotifications() {
        // Get all habits from data source
        // For each habit with reminderEnabled = true:
        // NotificationManager.shared.scheduleNotification(for: habit)
        
        // This depends on your data architecture
        // Example if using @EnvironmentObject:
        // habitStore.habits.filter { $0.reminderEnabled }
        //     .forEach { NotificationManager.shared.scheduleNotification(for: $0) }
    }
}
```

---

## 6. Habit Limit Warning

### Add Warning When Adding 11th Habit:

```swift
struct HabitListView: View {
    @StateObject private var habitStore = HabitStore()
    @State private var showLimitWarning = false
    
    var body: some View {
        // ... existing UI
        
        Button("+ Add Habit") {
            if habitStore.habits.count >= 10 {
                showLimitWarning = true
            } else {
                addNewHabit()
            }
        }
        .alert("You have 10 habits", isPresented: $showLimitWarning) {
            Button("Add Anyway") {
                addNewHabit()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Research shows focusing on fewer habits leads to better success. Are you sure you want to add more?")
        }
    }
    
    private func addNewHabit() {
        let newHabit = Habit(
            id: UUID(),
            name: "",
            createdDate: Date(),
            completions: [],
            reminderEnabled: false,
            reminderTime: nil
        )
        habitStore.habits.append(newHabit)
        // Navigate to edit screen
    }
}
```

---

## 7. Notification Handling When App Opens

### Update App Delegate / Scene Delegate:

```swift
// In AppDelegate or SceneDelegate
func application(_ application: UIApplication, 
                didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    
    // Set notification delegate
    UNUserNotificationCenter.current().delegate = self
    
    return true
}

// Handle notification tap
extension AppDelegate: UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                              didReceive response: UNNotificationResponse,
                              withCompletionHandler completionHandler: @escaping () -> Void) {
        
        // Notification was tapped - open app to main screen
        // The app will already open, you just need to navigate if needed
        
        completionHandler()
    }
    
    // Handle notification when app is in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                              willPresent notification: UNNotification,
                              withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        // Show notification even when app is open
        completionHandler([.banner, .sound])
    }
}
```

---

## 8. Migration from Old System

### On App Launch, Migrate Old Settings:

```swift
func migrateNotificationSettings() {
    // Check if old system was enabled
    if UserDefaults.standard.bool(forKey: "oldDailyNotificationEnabled") {
        // Cancel old notification
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["daily-reminder"])
        
        // Remove old setting
        UserDefaults.standard.removeObject(forKey: "oldDailyNotificationEnabled")
        
        // Set new master toggle to ON
        UserDefaults.standard.set(true, forKey: "allNotificationsEnabled")
        
        // Don't auto-enable reminders for existing habits
        // Let user configure per-habit reminders manually
    }
}

// Call this in app initialization
```

---

## 9. Testing Checklist

Before considering this feature complete, test:

### Basic Functionality:
- [ ] Toggle reminder ON for a habit
- [ ] Select custom time for reminder
- [ ] Toggle reminder OFF for a habit
- [ ] Notification fires at scheduled time
- [ ] Notification content shows correct habit name
- [ ] Tapping notification opens app

### Permission Handling:
- [ ] Permission request shown on first reminder enable
- [ ] If permission granted, reminder schedules correctly
- [ ] If permission denied, alert shown with Settings link
- [ ] Master toggle shows alert if permission denied
- [ ] Opening iOS Settings and enabling notifications works

### Multiple Habits:
- [ ] Enable reminders for 3 different habits at different times
- [ ] All 3 notifications fire at correct times
- [ ] Disabling one habit's reminder doesn't affect others
- [ ] Master toggle OFF cancels all notifications
- [ ] Master toggle back ON re-schedules all enabled reminders

### Edge Cases:
- [ ] Editing reminder time updates notification correctly
- [ ] Deleting habit cancels its notification
- [ ] App deletion clears all notifications
- [ ] Reinstall requires re-enabling reminders
- [ ] 10 habit warning shows when adding 11th habit
- [ ] Warning allows proceeding to add more habits

### UI/UX:
- [ ] Reminder toggle in habit form is clear
- [ ] Time picker only shows when toggle is ON
- [ ] Default time is 7:00 AM
- [ ] Time picker shows time in 12/24hr format based on device setting
- [ ] Settings screen master toggle is prominent
- [ ] Master toggle description is clear

---

## 10. Implementation Order

Build in this sequence:

1. **Update data model** (add reminderEnabled, reminderTime)
2. **Create NotificationManager** (centralized notification logic)
3. **Update habit form** (add reminder toggle + time picker)
4. **Add permission handling** (request, check status, alerts)
5. **Update Settings** (master toggle)
6. **Add habit limit warning** (10 habit soft limit)
7. **Remove old notification code** (clean up)
8. **Add migration logic** (for existing users)
9. **Test thoroughly** (use checklist above)

---

## 11. Important Notes

### Don't Forget:
- Store habit changes (with reminder fields) to persistent storage
- Update any habit list views to reflect reminder status (optional indicator)
- Cancel notification when habit is deleted
- Handle timezone correctly (use local time)
- Test on actual device (notifications don't work in simulator fully)

### Optional Enhancements (Future):
- Show small bell icon (🔔) on habits with reminders enabled
- In Settings, show list of habits with reminders (for visibility)
- Allow editing reminder time from main screen (long-press or swipe)
- "Test notification" button in Settings (sends sample notification)

---

## 12. Questions to Ask Claude Code

When implementing, you can ask Claude Code:

**Phase 1 - Data Model:**
"Update the Habit model to include reminderEnabled (Bool, default false) and reminderTime (Date?, optional) fields. Update all persistence code to store these new fields."

**Phase 2 - Notification Manager:**
"Create a NotificationManager singleton class that handles scheduling, canceling, and permission checking for local notifications. Use the code structure I provided in the implementation guide."

**Phase 3 - UI Updates:**
"Update the habit form to include a reminder toggle and time picker. Only show the time picker when the toggle is ON. Handle permission requests when the user first enables a reminder."

**Phase 4 - Settings:**
"Replace the old single notification toggle in Settings with a master 'All Notifications' toggle. When OFF, cancel all notifications. When ON, re-schedule notifications for all habits with reminders enabled."

**Phase 5 - Habit Limit:**
"Add a soft limit warning when the user tries to add their 11th habit. Show an alert with the message from the PRD. Allow them to proceed or cancel."

**Phase 6 - Cleanup:**
"Remove the old single 10 AM notification code. Clean up any references to the old notification system."

**Phase 7 - Testing:**
"Let's test the notification system thoroughly using the testing checklist. Start with basic functionality."

---

## Summary

This migration replaces a simple system (one daily notification) with a flexible system (per-habit optional reminders). The key improvements:

✅ Users control exactly which habits get reminders
✅ Users set custom times per habit
✅ Master toggle for easy on/off
✅ Proper permission handling
✅ Scales to any number of habits (within iOS 64 limit)
✅ No server infrastructure needed
✅ Works offline

The implementation is more complex but significantly more useful and aligns with how all top habit trackers work.
