# Habit Tracker iOS App

A minimal, local-first habit tracking app built with SwiftUI and Core Data for iOS 17+.

## Project Overview

This is the complete source code for the Habit Tracker app as specified in the PRD. The app emphasizes simplicity with just 2 screens, daily check-ins, and minimal friction.

## Features

- ✅ Daily habit check-ins with tap-to-toggle checkboxes
- ✅ Add, edit, and delete habits with inline editing
- ✅ Date navigation to view past days (read-only)
- ✅ Completion counter per day
- ✅ Daily 10 AM notifications
- ✅ Haptic feedback on interactions
- ✅ Auto dark mode support
- ✅ Local-first (no authentication, no cloud sync)
- ✅ 60 character limit on habit names
- ✅ Empty state for first launch

## Tech Stack

- **Framework**: SwiftUI (iOS 17+)
- **Data**: Core Data (traditional, not SwiftData)
- **Design**: Clean, card-based UI with orange accents (#FF5722)
- **Notifications**: UNUserNotificationCenter
- **State Management**: @FetchRequest + ViewModels

## Setup Instructions

### Option 1: Create New Xcode Project (Recommended)

1. **Open Xcode** and select "Create New Project"
2. Choose **iOS** → **App** template
3. Configure the project:
   - Product Name: `HabitTracker`
   - Interface: **SwiftUI**
   - Storage: **Core Data**
   - Language: **Swift**
   - Minimum Deployments: **iOS 17.0**
4. Save the project in a different location
5. **Delete** the default files Xcode creates:
   - `ContentView.swift`
   - `HabitTracker.xcdatamodeld`
   - `Persistence.swift` (if present)
6. **Drag and drop** the entire `HabitTracker` folder from this directory into your Xcode project navigator
7. When prompted, select:
   - ✅ Copy items if needed
   - ✅ Create groups
   - ✅ Add to targets: HabitTracker

### Option 2: Use Existing Xcode Project

If you already have an Xcode project:

1. Delete the old source files
2. Drag the `HabitTracker` folder into your project
3. Ensure all files are added to the target

### Post-Setup Configuration

1. **Configure App Icons** (optional):
   - Add app icon assets to `Resources/Assets.xcassets`

2. **Add Orange Accent Color**:
   - Open `Assets.xcassets`
   - Add new Color Set named "AccentOrange"
   - Set the color to #FF5722 (RGB: 255, 87, 34)

3. **Configure Info.plist**:
   - Add `NSUserNotificationsUsageDescription` key with value:
     ```
     We'd like to send you daily reminders to help you stay on track with your habits.
     ```

4. **Set Deployment Target**:
   - Select your project in Xcode
   - Under "Deployment Info", set minimum to **iOS 17.0**

5. **Enable Notifications Capability**:
   - Select your target → Signing & Capabilities
   - Click "+ Capability"
   - Add "Push Notifications" (for local notifications)

## Project Structure

```
HabitTracker/
├── HabitTrackerApp.swift              # App entry point
├── Core/
│   ├── Persistence/
│   │   ├── PersistenceController.swift
│   │   ├── HabitTracker.xcdatamodeld
│   │   └── Extensions/
│   │       ├── Habit+CoreData.swift
│   │       └── DailyLog+CoreData.swift
│   ├── Services/
│   │   ├── NotificationManager.swift
│   │   └── DateService.swift
│   └── Utilities/
│       └── Constants.swift
├── Features/
│   ├── HabitList/
│   │   ├── Views/
│   │   │   ├── HabitListView.swift
│   │   │   ├── HabitRowView.swift
│   │   │   ├── AddHabitView.swift
│   │   │   ├── DateNavigationView.swift
│   │   │   └── EmptyStateView.swift
│   │   └── ViewModels/
│   │       └── HabitListViewModel.swift
│   └── Settings/
│       ├── Views/
│       │   └── SettingsView.swift
│       └── ViewModels/
│           └── SettingsViewModel.swift
├── Design/
│   ├── Theme.swift
│   └── Components/
│       ├── CheckboxView.swift
│       └── CardView.swift
└── Resources/
    └── Assets.xcassets
```

## Building and Running

1. Select a simulator or physical device (iOS 17+)
2. Press **Cmd+R** to build and run
3. For notifications to work on simulator:
   - Enable notifications when prompted
   - Notifications will appear even when app is in foreground

## Core Data Model

### Habit Entity
- `id`: UUID
- `name`: String (1-60 chars)
- `createdAt`: Date (for sorting)
- `sortOrder`: Int16 (optional, for future reordering)
- `logs`: Relationship → DailyLog (cascade delete)

### DailyLog Entity
- `id`: UUID
- `date`: Date (normalized to midnight)
- `completed`: Bool
- `completedAt`: Date? (exact completion time)
- `habit`: Relationship → Habit

## Testing Checklist

- [ ] **Add Habit**: Tap "+ Add habit", type name (test 60 char limit), save
- [ ] **Toggle Habit**: Tap checkbox for today's habit (verify haptic feedback)
- [ ] **Navigate Past**: Tap left arrow, verify past date is read-only (grayed)
- [ ] **Navigate Future**: Verify right arrow is disabled on today's view
- [ ] **Delete Habit**: Long-press habit, delete, confirm dialog
- [ ] **Edit Habit**: Long-press habit, edit name, save
- [ ] **Progress Counter**: Verify "X/Y completed" updates correctly
- [ ] **Empty State**: Delete all habits, verify first launch message
- [ ] **Notifications**: Enable in settings, verify 10 AM reminder scheduled
- [ ] **Persistence**: Force quit app, reopen, verify habits and logs persist
- [ ] **Dark Mode**: Toggle system dark mode, verify UI adapts correctly

## Troubleshooting

### Build Errors

**"Cannot find type 'Habit' in scope"**
- Ensure `Habit+CoreData.swift` and `DailyLog+CoreData.swift` are added to your target
- Clean build folder (Cmd+Shift+K) and rebuild

**"Failed to load Core Data stack"**
- Verify `HabitTracker.xcdatamodeld` is in the project
- Check that the model name in `PersistenceController.swift` matches the file name

**"Missing AccentOrange color"**
- Create a color asset named "AccentOrange" in Assets.xcassets
- Or temporarily replace `Theme.Colors.accentOrange` with `.orange` for testing

### Runtime Issues

**Notifications not appearing**
- Ensure you granted notification permission
- Check notification settings in iOS Settings app
- Verify notification is scheduled: Add debug code to `NotificationManager.listPendingNotifications()`

**App crashes on launch**
- Check Core Data model integrity
- Verify all files are added to the correct target
- Check console for specific error messages

## Development Notes

### Key Architectural Decisions

- **Core Data over SwiftData**: More mature, better documentation for date-based queries
- **Lazy Log Creation**: Logs created only when user interacts (not pre-populated)
- **Date Normalization**: All dates stored as midnight for consistent queries
- **No Future Dates**: Right arrow disabled when viewing today
- **Past Dates Read-Only**: Prevents editing historical data

### Design System

**Colors:**
- Accent Orange: #FF5722
- Background: System grouped background (adapts to dark mode)
- Cards: System background (white in light, dark in dark mode)

**Typography:**
- All text uses SF Pro (system font)
- Semantic font styles (.title2, .headline, .body, .caption)

**Spacing:**
- Card padding: 16pt
- Element spacing: 16pt vertical, 12pt horizontal
- Corner radius: 12pt

## Future Enhancements

Not included in MVP but can be added later:
- Statistics screen (streaks, completion rates)
- Custom notification time
- Habit categories/tags
- Data export (CSV/JSON)
- Home screen widget
- Siri shortcuts
- StoreKit monetization
- Manual habit reordering

## Credits

Built according to the PRD specifications with design inspiration from mymind app.

**Version**: 1.0.0
**Platform**: iOS 17+
**License**: Proprietary
