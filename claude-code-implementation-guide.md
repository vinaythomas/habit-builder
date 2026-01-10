# Implementation Guide for Claude Code: Progress Tracking Features

## Context
This is an addendum to the main Habit Tracker PRD. We're adding progress tracking (streak counters) and a habit detail screen while maintaining the app's minimal philosophy.

---

## 1. Update Main Screen - Add Streak Display

### Current State:
```
Habit cards show:
- Habit name
- Checkbox
```

### New State:
```
Habit cards show:
- Habit name
- Streak count (below name, small gray text)
- Checkbox (left side)
- Chevron › (right side)
```

### Visual Layout:
```
┌─────────────────────────────────────┐
│  ○  Daily Reading               ›   │
│     5 days                           │
└─────────────────────────────────────┘
```

### Implementation Details:

**Streak Display:**
- Text: "[number] day" or "[number] days"
- Font: Small (13-14pt), gray color (#666666 or similar)
- Position: Below habit name, left-aligned with name
- Special case: New habits show "New" badge instead of "0 days"

**Chevron:**
- Standard iOS chevron (›) symbol
- Position: Far right edge of card
- Color: Light gray (#CCCCCC)
- Size: ~20pt
- Always visible (not hidden)

**Checkbox:**
- Position: Far left of card
- Minimum tap target: 44x44pt
- Clear visual boundary (circle with border)

---

## 2. Implement Two Tap Zones

### Tap Zone Architecture:

```
Card Layout:
├─ Left 20%: Checkbox tap zone
│  └─ Action: Toggle complete/incomplete
└─ Right 80%: Card tap zone
   └─ Action: Navigate to Habit Detail Screen
```

### Implementation Notes:

**iOS (SwiftUI):**
```swift
// Pseudocode structure:
HStack {
    // Checkbox zone (20%)
    Button(action: toggleComplete) {
        Circle() // checkbox
    }
    .frame(width: cardWidth * 0.2)
    
    // Card tap zone (80%)
    Button(action: openDetail) {
        VStack(alignment: .leading) {
            Text(habitName)
            Text(streakText).foregroundColor(.gray)
        }
        Spacer()
        Image(systemName: "chevron.right")
    }
    .frame(width: cardWidth * 0.8)
}
```

**Key Requirements:**
- Tap zones must not overlap
- Checkbox tap should NOT trigger card navigation
- Card tap should NOT trigger checkbox toggle
- Both zones should have appropriate press states
- Haptic feedback on checkbox toggle

---

## 3. Streak Calculation Logic

### Rules:
1. New habit starts with "New" badge (no streak count)
2. After first completion: Shows "1 day"
3. Each consecutive day completed: Increment by 1
4. Miss a day: Reset to "0 days"
5. "0 days" shows for habits that were previously completed but streak was broken

### Data Model:
```
Habit {
    name: String
    createdDate: Date
    completions: [Date] // Array of dates when habit was marked complete
    
    // Computed properties:
    var currentStreak: Int {
        // Calculate consecutive days from today backwards
    }
    
    var isNew: Bool {
        return completions.isEmpty
    }
    
    var streakText: String {
        if isNew { return "New" }
        if currentStreak == 1 { return "1 day" }
        return "\(currentStreak) days"
    }
}
```

### Streak Calculation Algorithm:
```
function calculateCurrentStreak(completions: [Date]) -> Int:
    if completions is empty:
        return 0
    
    sort completions in descending order (most recent first)
    
    streak = 0
    currentDate = today
    
    for each date in completions:
        if date equals currentDate:
            streak += 1
            currentDate = currentDate minus 1 day
        else:
            break
    
    return streak
```

---

## 4. Create Habit Detail Screen

### Screen Layout:

```
┌─────────────────────────────────────┐
│ ← Back                              │
│                                      │
│ Daily Reading Journey                │
│                                      │
│ ┌────────────────────────────────┐  │
│ │ You've read for 12 days this   │  │
│ │ month. You're currently on a   │  │
│ │ 4-day streak!                  │  │
│ └────────────────────────────────┘  │
│                                      │
│ Your Pattern                         │
│                                      │
│ [Calendar Grid]                      │
│  M  T  W  T  F  S  S                │
│  ●  ○  ●  ●  ○  ●  ○                │
│  ●  ●  ○  ●  ●  ...                 │
│                                      │
└─────────────────────────────────────┘
```

### Components:

**1. Navigation Bar:**
- Back button (< Back) on left
- Title: "[Habit Name] Journey"

**2. Narrative Summary (Blue card/box):**
- Background: Light blue (#E3F2FD or similar)
- Padding: 16pt all sides
- Corner radius: 8pt
- Text: 
  - Line 1: "You've [done habit] for X days this month."
  - Line 2: "You're currently on a X-day streak!"
- Font: 16pt, medium weight
- Special case: If no completions: "You haven't completed this yet. Start today!"

**3. Calendar Section:**
- Header: "Your Pattern" (gray text, 14pt)
- Calendar grid showing current month
- Days of week labels (M T W T F S S)
- Grid layout: 7 columns (days) x 5-6 rows (weeks)
- Each day is a circle:
  - Completed: Blue filled circle (●)
  - Not completed: Gray empty circle (○)
  - Future dates: No circle (blank)
  - Today: Blue circle with outline

**4. Optional: Checkbox**
- Could include checkbox at bottom to mark complete from this screen
- Same style as main screen

---

## 5. Data Structure Updates

### Add to existing Habit model:

```
Habit {
    // Existing fields
    id: UUID
    name: String
    createdDate: Date
    
    // New fields for progress tracking
    completions: [Date] // Dates when habit was completed
    
    // Computed properties
    var currentStreak: Int { ... }
    var completionsThisMonth: Int { ... }
    var isNew: Bool { ... }
    var streakText: String { ... }
}
```

### Completion tracking:
```
function markComplete(date: Date) {
    if !completions.contains(date) {
        completions.append(date)
        save()
    }
}

function markIncomplete(date: Date) {
    completions.removeAll { $0 == date }
    save()
}

function isCompleted(date: Date) -> Bool {
    return completions.contains(date)
}
```

---

## 6. Visual Design Specifications

### Colors:
- Streak text: #666666 (gray)
- "New" badge: Same gray or slightly lighter
- Chevron: #CCCCCC (light gray)
- Completed habit checkbox: Blue (use app's primary blue)
- Incomplete checkbox: Gray outline
- Calendar completed day: Blue filled circle
- Calendar incomplete day: Gray outline circle
- Narrative box background: #E3F2FD (light blue)

### Typography:
- Habit name: 17pt, semibold
- Streak text: 13pt, regular
- "New" badge: 13pt, regular
- Detail screen narrative: 16pt, medium
- Calendar header: 14pt, medium
- Calendar days: 12pt, regular

### Spacing:
- Card padding: 16pt
- Space between habit name and streak: 4pt
- Space between habits: 12pt
- Checkbox size: 24pt
- Chevron size: 20pt
- Calendar cell size: 40x40pt
- Spacing between calendar cells: 8pt

---

## 7. User Interaction Details

### Main Screen Interactions:

**Tap Checkbox:**
1. Haptic feedback (light impact)
2. Toggle visual state (filled ↔ empty)
3. Update streak count (if needed)
4. Save state
5. No navigation

**Tap Card:**
1. No haptic feedback (standard navigation)
2. Push Habit Detail Screen onto navigation stack
3. Pass habit data to detail screen
4. Standard iOS slide-in animation

**Visual Feedback:**
- Checkbox: Immediate visual toggle
- Card: Subtle press state (slight scale down 0.98x or opacity 0.9)
- Smooth animations (0.2s duration)

### Detail Screen Interactions:

**Back Button:**
1. Standard navigation back gesture
2. Swipe from left edge also works
3. Pop screen from navigation stack
4. Return to main screen

**Mark Complete (if checkbox present):**
1. Same behavior as main screen checkbox
2. Updates both detail view and main screen when returning

---

## 8. Edge Cases to Handle

### Streak Calculation:
- What if user changes device timezone? → Use calendar date, not absolute time
- What if user marks habit complete multiple times same day? → Only count once
- What if user opens app for first time today? → All habits should be unmarked

### New Habit Behavior:
- Show "New" until first completion
- After first completion, show "1 day"
- "New" badge should be same visual style as streak text

### Calendar Display:
- Show only current month (don't scroll back to past months)
- Future dates should be empty/blank, not marked incomplete
- Handle months with different numbers of days

### Detail Screen:
- If habit never completed: "You haven't completed this yet. Start today!"
- If completed today: Calendar should show today as completed
- If returning from detail to main: Main screen should reflect any changes

---

## 9. Testing Checklist

Before marking this feature complete, test:

- [ ] Tap checkbox toggles habit without opening detail
- [ ] Tap card (not checkbox) opens detail screen
- [ ] Chevron is visible on all habit cards
- [ ] "New" badge shows for new habits
- [ ] Streak increments correctly for consecutive days
- [ ] Streak resets to 0 when day is missed
- [ ] Singular "1 day" vs plural "2 days" works
- [ ] Detail screen shows correct narrative
- [ ] Calendar shows correct completed/incomplete days
- [ ] Back button returns to main screen
- [ ] Detail screen updates when habit marked complete
- [ ] Main screen updates when returning from detail
- [ ] Haptic feedback works on checkbox tap
- [ ] No haptic on card tap
- [ ] Press states work correctly
- [ ] Layout works on different iPhone sizes

---

## 10. Implementation Priority

Build in this order:

1. **Add streak calculation logic** to data model
2. **Update main screen** to display streak text
3. **Add chevron** to habit cards
4. **Implement tap zones** (checkbox vs card)
5. **Create habit detail screen** with static layout
6. **Add calendar view** to detail screen
7. **Wire up navigation** (card tap → detail screen)
8. **Polish visual details** (colors, spacing, animations)
9. **Test all interactions** thoroughly

---

## Questions to Ask Claude Code

When implementing with Claude Code, you can ask:

1. "Please add streak tracking to the habit model following the implementation guide"
2. "Update the main screen to show streak counts below each habit"
3. "Add a chevron to the right side of each habit card"
4. "Implement the two-tap-zone system: checkbox on left, card tap on right"
5. "Create the habit detail screen with the narrative summary and calendar"
6. "Wire up navigation from main screen to detail screen"
7. "Test the interactions and fix any issues"

You can also share this entire guide with Claude Code in one go.
