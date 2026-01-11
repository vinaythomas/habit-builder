# Habit Tracker - Product Requirements Document

## Overview
A minimal habit tracking app that removes all friction between the user and logging their daily habits. No stats, no streaks, no gamification—just simple daily check-ins.

---

## Core User Flow
1. User opens app
2. User sees today's habits as a simple list
3. User taps each habit to mark complete/incomplete
4. User closes app

That's it.

---

## App Structure

### Screens
The app consists of **3 screens total**:

1. **Main Screen** (Daily Habit List)
   - Primary screen where users spend 99% of their time
   - Shows today's date, habits with streak counts, completion counter
   - Date navigation arrows
   - Settings icon in top right corner
   - Each habit card shows: habit name, current streak, checkbox, and chevron

2. **Habit Detail Screen**
   - Accessed by tapping habit card on main screen
   - Shows individual habit's progress and story
   - Narrative summary of progress
   - Calendar view of completions
   - Can mark habit complete from this screen
   - Back button to return to main screen

3. **Settings Screen**
   - Accessed via small settings icon on main screen
   - Contains:
     - Notification toggle (ON/OFF)
     - About section (app version, privacy policy link, terms of service link, support email)
   - That's it—no other settings

### No Login/Authentication
- App is local-first with no user accounts
- No sign up, login, or logout flows
- All data stored locally on device
- Simpler, faster, more private
- Apple handles app purchases/subscriptions via StoreKit (no custom auth needed)

### First Launch Experience
- Not a separate screen—just the empty state of the main screen
- Shows one line of copy: "Start building better habits. Add your first one below."
- "+ Add habit" button is immediately visible
- User can start adding habits right away

### Navigation Structure
```
Main Screen (Daily Habit List)
├─ Left/Right arrows → Navigate between dates
├─ + Add habit → Inline text field appears
├─ Long-press habit → Edit mode
├─ Swipe left habit → Delete button
├─ Tap checkbox (left 20% of card) → Toggle complete/incomplete
├─ Tap card (right 80% of card) → Habit Detail Screen
│   └─ Back button → Return to Main Screen
└─ Settings icon → Settings Screen
    └─ Back button → Return to Main Screen
```

**Simple, linear navigation. No nested screens or complex flows.**

---

## Features

### 1. Add New Habit
- Tap "+ Add habit" button
- Text field appears inline
- Enter habit name (e.g., "Walk 10k steps" or "No sugar today")
- **Optional: Set reminder** via toggle and time picker
- Tap "Save"
- Habit appears in daily list immediately
- **No type selection needed**—user phrases the habit however makes sense to them
- **Character limit**: 60 characters maximum
- **Soft limit**: Warning shown when adding 11th habit (doesn't block, just warns about focus)
- Warning message: "You have 10 habits. Research shows focusing on fewer habits leads to better success. Are you sure you want to add more?"

### 2. Edit Habit
- Long-press on habit name
- Text becomes editable
- Change the name
- Tap outside or press "Done" to save

### 3. Delete Habit
- Swipe left on habit
- Delete button appears
- Tap to confirm deletion
- Habit is removed from all future days (past logs remain in history)

### 4. Daily Check-In (Main Screen)
- Shows today's date at top (e.g., "Today's habits - 10th Jan")
- Completion counter below date (e.g., "1/3 completed")
- All habits listed with large checkboxes
- **Tap checkbox once** = mark complete (checkbox fills with checkmark)
- **Tap again** = mark incomplete (checkbox empties)
- Can toggle on/off multiple times throughout the day
- State saves automatically
- **Haptic feedback** when checking/unchecking habits

### 5. Navigate to Past Days
- **Left arrow** = go to previous day
- **Right arrow** = go to next day (disabled when on today's date)
- Can navigate back unlimited days to the first day user added a habit
- Past dates show header like "Today's status - 9th Jan"
- Past dates have subtle visual cue (grayed header or "Past day" label)
- **Cannot edit past days**—checkboxes show final logged state but are not interactive
- No "+ Add habit" button on past dates

### 6. Navigate to Future Dates
- Right arrow is **disabled/grayed out** when viewing today's date
- Cannot view or interact with future dates
- Tapping left from today goes to yesterday; tapping right from yesterday returns to today

### 7. Midnight Reset
- At 12:00 AM, all habits reset to unmarked for the new day
- Yesterday's completion status is permanently saved
- User starts fresh each morning
- **If app is open at midnight**: No auto-refresh, date changes on next app open

### 8. Habit Reminders (Per-Habit Notifications)
- Each habit can have **one optional daily reminder**
- User sets specific time via time picker in habit edit screen
- **Default: OFF** (user must explicitly enable per habit)
- Reminder message format: "Time to [habit name]"
- Tapping notification opens app to main screen
- Uses iOS local notifications (no server required)
- Daily repeating schedule

### 9. Notification Settings
- **Master toggle** in Settings screen: "All Notifications" ON/OFF
- When master toggle OFF: Disables all habit reminders
- When master toggle ON: Individual habits can enable/disable their own reminders
- Each habit's reminder can be toggled independently
- Permission request shown when user enables first reminder
- If permission denied: Alert directs user to iOS Settings

### 10. Settings Screen
- Accessed via settings icon on main screen
- **Notifications section:**
  - Master toggle: "All Notifications" ON/OFF
  - When OFF: Disables all habit reminders
  - When ON: Individual habits control their own reminders
- **About section**: 
  - App version number
  - Privacy Policy link
  - Terms of Service link
  - Support email/contact
- No other settings or options
- Simple back button returns to main screen

### 11. Progress Tracking (Streak Counter)
- Each habit on main screen displays current streak count below habit name
- Format: "X days" or "X day" (e.g., "5 days", "1 day")
- Shows as small, gray text - non-intrusive
- Streak increments when habit is marked complete on consecutive days
- Streak resets to "0 days" when a day is missed
- New habits show "New" badge instead of streak until first completion
- No celebration animations or messaging when streaks are achieved
- No comparison to "best streak" or historical data on main screen

### 12. Habit Detail Screen
- Accessed by tapping anywhere on habit card (except checkbox)
- Shows detailed progress for individual habit
- **Screen title**: "[Habit Name] Journey" (e.g., "Daily Reading Journey")
- **Narrative summary**: 
  - "You've [done habit] for X days this month."
  - "You're currently on a X-day streak!"
- **Calendar view**: 
  - Simple monthly grid showing current month
  - Blue dots = days habit was completed
  - Gray dots = days habit was not completed
  - Future dates shown as empty/blank
- **Navigation**: Back button or swipe to return to main screen
- **Marking complete**: Checkbox also visible on detail screen, can mark complete here
- **What's NOT included**:
  - No "milestones" or achievement badges
  - No "personal best" or longest streak comparisons
  - No completion percentages or analytics
  - No graphs or trend lines
  - No time tracking or duration metrics

### 13. Main Screen Interaction Design
- Each habit card has two distinct tap zones:
  - **Left 20%**: Checkbox area - tap to toggle complete/incomplete
  - **Right 80%**: Card area - tap to open habit detail screen
- **Visual indicators**:
  - Checkbox: Clear circular button (minimum 44x44pt tap target)
  - Chevron (›): Small arrow on far right of card, always visible
  - Card: Subtle press state when tapped
- **Checkbox behavior**:
  - Single tap toggles between complete (filled) and incomplete (empty)
  - Haptic feedback on toggle
  - No accidental activations from card taps
- **Card tap behavior**:
  - Opens habit detail screen
  - Standard iOS drill-down pattern
  - Chevron indicates "tap for more"

---

## What This App Does NOT Include
- No login/authentication system
- No user accounts or profiles
- No cloud sync or backup (local storage only)
- No positive/negative habit type selector
- No calendar month view for navigation (just arrow navigation)
- No completion percentages or rates
- No notifications per habit (only one daily reminder)
- No social features or sharing
- No graphs or trend lines (except simple calendar view in detail screen)
- No habit scheduling (weekly, every-other-day, etc.)—all habits are daily
- No notes or comments on habits
- No separate onboarding/welcome screens
- No tutorial screens
- No reordering of habits
- No categories or tags
- No dark/light mode toggle (follows system preference automatically)
- No "milestones" or achievement badges
- No "personal best" or longest streak comparisons
- No time tracking or duration metrics
- No "habit formed" celebrations at 21/30/66 days

---

## Non-Functional Requirements

### Data & Storage
- **Local data persistence**: Habits and logs save locally on device (no cloud sync)
- **Data retention**: All historical logs preserved indefinitely
- **App state persistence**: Remember which date user was viewing when they closed the app
- **Habit order preservation**: Habits stay in the order they were created

### Performance
- **Instant load time**: App opens directly to today's habits in <1 second
- **Immediate checkbox response**: No lag when marking habits complete
- **Smooth date navigation**: Arrow taps load previous/next day instantly

### Platform & Technical
- **Platform**: iOS first (better monetization potential)
- **Authentication**: None—no login/signup required
- **Data storage**: Local only (CoreData or UserDefaults), no cloud sync
- **Monetization**: Handled via Apple's StoreKit (one-time purchase or subscription)
- **Offline functionality**: Must work without internet connection (always works since it's local-first)
- **App permissions**: Notification permission (requested when user enables first reminder)
- **Dark mode**: Automatically follows system dark/light mode preference (no manual toggle needed)
- **Notifications**: iOS local notifications (UNUserNotificationCenter), no server required
- **Notification limit**: iOS allows 64 pending local notifications per app (more than sufficient for typical usage)

### Design & UX
- **Accessibility**: Screen reader support, minimum tap target sizes, sufficient contrast
- **Haptic feedback**: Subtle vibration when checking off habits
- **Empty state**: Shows "+ Add habit" button on day 1
- **First launch**: One line of copy + option to add first habit (e.g., "Start building better habits. Add your first one below.")

### Edge Cases & Rules
- **Timezone handling**: Habits tied to calendar date in current timezone; notifications use local time (7 AM reminder fires at 7 AM wherever user is)
- **Habit limit**: Soft limit at 10 habits (shows warning: "You have 10 habits. Research shows focusing on fewer habits leads to better success."); no hard block, user can add more
- **Habit name length**: 60 character maximum
- **Deletion confirmation**: Swipe to reveal delete button, tap to confirm (two-step process)
- **Midnight transition**: No auto-refresh if app is open; date changes on next app open
- **Habit order**: Habits appear in creation order (first created = top of list)
- **Notification permission denied**: Show alert directing user to iOS Settings; reminder toggle remains but notifications won't fire
- **64 notification limit**: iOS limit is 64 pending notifications per app; if user approaches limit, show warning (unlikely scenario)
- **App deletion/reinstall**: iOS clears notifications on app deletion; user must re-enable reminders after reinstall (expected behavior)

---

## Design Principles
- **Minimal cognitive load**: User should understand everything instantly
- **Fast interaction**: Open app → tap habits → close app in under 10 seconds
- **No guilt**: Missing a day is just missing a day—no shame, no "broken streak" messaging
- **Clarity over cleverness**: Plain language, obvious interactions
- **Focus on the action**: Everything serves the single purpose of daily habit logging
- **Progress as motivation, not pressure**: Streaks encourage consistency without creating anxiety
- **Habits are forever**: No "finish line" or completion goals—focus on ongoing practice
- **Intentional depth**: Main screen is fast, detail screen rewards curiosity

---

## Success Metric
User logs at least one habit per day for 30+ consecutive days.

---

## Future Considerations (Not Building Now)
- Data export (CSV/JSON)
- Backup/restore for new devices
- Multiple daily check-ins per habit
- Home screen widget
- Android version
- Calendar month view for quick date jumping
- Habit reordering via drag-and-drop
