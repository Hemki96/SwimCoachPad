# SwimCoachPad Design System

## Overview

The SwimCoachPad Design System provides a comprehensive set of design tokens, components, and guidelines for creating consistent, accessible, and professional swimming coaching interfaces for iPadOS.

## Table of Contents

1. [Color System](#color-system)
2. [Typography](#typography)
3. [Components](#components)
4. [Haptics & Audio](#haptics--audio)
5. [Accessibility](#accessibility)
6. [Usage Guidelines](#usage-guidelines)

## Color System

### Semantic Colors

The design system uses semantic colors to convey meaning and state:

- **Success** (`Color.success`): Green (#33CC66) - Used for positive actions, completed tasks, goals achieved
- **Warning** (`Color.warning`): Yellow (#FFCC00) - Used for caution states, countdown timers
- **Danger** (`Color.danger`): Red (#FF4D4D) - Used for errors, stop actions, critical alerts
- **Neutral** (`Color.neutral`): Gray (#999999) - Used for inactive states, secondary information

### Background Colors

Light and dark mode compatible background colors:

- **Primary** (`Color.backgroundPrimary`): Main app background
- **Secondary** (`Color.backgroundSecondary`): Card backgrounds, elevated surfaces
- **Tertiary** (`Color.backgroundTertiary`): Progress bars, subtle backgrounds

### Text Colors

Hierarchical text colors for proper contrast:

- **Primary** (`Color.textPrimary`): Main text, headings
- **Secondary** (`Color.textSecondary`): Body text, descriptions
- **Tertiary** (`Color.textTertiary`): Captions, metadata

### Interactive Colors

Colors for interactive elements:

- **Primary** (`Color.interactivePrimary`): Primary buttons, active states
- **Secondary** (`Color.interactiveSecondary`): Secondary buttons, links
- **Disabled** (`Color.interactiveDisabled`): Disabled states

## Typography

### Large Display Timer

```swift
Typography.largeDisplayTimer // 72pt, bold, monospaced
```

Used for the main timer display in training sessions.

### Title Styles

```swift
Typography.titleLarge    // 34pt, bold
Typography.titleMedium   // 28pt, semibold
Typography.titleSmall    // 22pt, semibold
```

Used for section headers and navigation titles.

### Body Styles

```swift
Typography.bodyLarge     // 17pt, regular
Typography.bodyMedium    // 15pt, regular
Typography.bodySmall     // 13pt, regular
```

Used for main content text with different emphasis levels.

### Monospaced Styles

```swift
Typography.monospacedLarge   // 24pt, medium
Typography.monospacedMedium  // 17pt, regular
Typography.monospacedSmall   // 13pt, regular
```

Used for timers, numbers, and data that should maintain consistent character width.

### Text Extensions

The design system provides convenient extensions for applying typography:

```swift
Text("Timer Display").largeDisplayTimer()
Text("Section Title").titleLarge()
Text("Body content").bodyMedium()
Text("12:34:56").monospacedLarge()
```

## Components

### Primary Button (XXL)

```swift
PrimaryButton("Start Timer") {
    // Action
}
```

- **Size**: 64pt height (XXL for accessibility)
- **Features**: Loading states, disabled states, haptic feedback
- **Accessibility**: VoiceOver labels, minimum hit target

### Swim Toggle

```swift
SwimToggle("Auto Start", subtitle: "Automatically start next interval", isOn: $toggleValue)
```

- **Features**: Title and optional subtitle, semantic colors
- **Accessibility**: Combined accessibility element with proper labels

### Tag

```swift
Tag("Active", color: .success, size: .medium)
```

- **Sizes**: Small, Medium, Large
- **Colors**: Semantic colors (success, warning, danger, neutral)
- **Accessibility**: Proper labels for VoiceOver

### Card

```swift
Card {
    VStack {
        Text("Card Content")
    }
}
```

- **Features**: Configurable padding, background color, shadow
- **Accessibility**: Dynamic Type support

### Swim Gauge

```swift
SwimGauge(
    value: 7,
    maxValue: 10,
    title: "Completed Sets",
    subtitle: "3 sets remaining",
    color: .success
)
```

- **Features**: Progress visualization, animated updates
- **Accessibility**: Combined accessibility with progress percentage

## Haptics & Audio

### HapticsAudioManager

Centralized manager for haptic and audio feedback:

```swift
let hapticsManager = HapticsAudioManager.shared

// Start timer feedback
hapticsManager.playStartBeep()

// Countdown feedback
hapticsManager.playCountdownBeep()

// Goal achieved feedback
hapticsManager.playGoalAchieved()
```

### Feedback Types

- **Start Beep**: High-intensity haptic + audio for timer start
- **Countdown Beep**: Medium-intensity haptic + audio for countdown
- **Goal Achieved**: Success notification haptic + audio
- **Warning**: Warning notification haptic + audio
- **Error**: Error notification haptic + audio

### Haptic Feedback Extensions

```swift
Button("Tap me") { }
    .hapticFeedback(.medium)
```

## Accessibility

### VoiceOver Support

Comprehensive VoiceOver labels for all timer-related elements:

```swift
// Timer accessibility
Text("12:34:56")
    .withTimerAccessibility(
        timeElapsed: 45296,
        isRunning: true,
        currentRep: 3,
        totalReps: 10
    )

// Rest timer accessibility
Text("Rest: 00:30")
    .withRestTimerAccessibility(
        restTimeRemaining: 30,
        isResting: true
    )

// Repetition accessibility
Text("Rep 3 of 10")
    .withRepetitionAccessibility(
        currentRep: 3,
        totalReps: 10
    )
```

### Dynamic Type

All components support Dynamic Type for better readability:

```swift
Text("Content")
    .dynamicTypeSupport()
```

### Hit Targets

Minimum 48pt hit targets for all interactive elements:

```swift
Button("Tap") { }
    .minimumHitTarget() // 48pt minimum
```

### VoiceOver Announcements

```swift
let announcer = AccessibilityAnnouncer.shared

announcer.announceTimerStart()
announcer.announceGoalAchieved()
announcer.announceWarning("Time is running out")
```

## Usage Guidelines

### Design Principles

1. **Consistency**: Use design system components consistently across the app
2. **Accessibility First**: All components must be accessible by default
3. **Semantic Colors**: Use semantic colors to convey meaning, not just decoration
4. **Typography Hierarchy**: Use typography styles to create clear information hierarchy
5. **Feedback**: Provide appropriate haptic and audio feedback for user actions

### Implementation

#### Using the Design System

```swift
import SwiftUI

struct MyView: View {
    var body: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Use semantic colors
            Text("Success Message")
                .foregroundColor(.success)
            
            // Use typography
            Text("Title").titleLarge()
            Text("Body").bodyMedium()
            
            // Use components
            PrimaryButton("Action") {
                // Handle action
            }
            
            // Use cards
            Card {
                Text("Card content")
            }
        }
        .padding(Constants.Design.padding)
        .background(Color.backgroundPrimary)
    }
}
```

#### Accessibility Implementation

```swift
struct TimerView: View {
    @StateObject private var timerManager = TimerManager()
    
    var body: some View {
        VStack {
            Text(timerManager.formattedTime)
                .largeDisplayTimer()
                .withTimerAccessibility(
                    timeElapsed: timerManager.timeElapsed,
                    isRunning: timerManager.isRunning
                )
            
            PrimaryButton("Start") {
                timerManager.start()
                HapticsAudioManager.shared.playStartBeep()
            }
            .withStartStopAccessibility(isRunning: timerManager.isRunning)
        }
    }
}
```

### Constants

The design system provides centralized constants:

```swift
Constants.Design.cornerRadius      // 12pt
Constants.Design.padding          // 16pt
Constants.Design.componentSpacing // 16pt
Constants.Design.sectionSpacing   // 24pt
Constants.Design.buttonHeight     // 64pt (XXL)
Constants.Accessibility.minimumHitTargetSize // 48pt
```

### Best Practices

1. **Always use design system components** instead of creating custom ones
2. **Test with VoiceOver** to ensure accessibility
3. **Use semantic colors** appropriately for their intended meaning
4. **Provide haptic feedback** for important user actions
5. **Support Dynamic Type** for better readability
6. **Maintain minimum hit targets** for all interactive elements
7. **Use proper typography hierarchy** for clear information structure

## File Structure

```
SwimCoachPad/Core/DesignSystem/
├── Colors.swift              // Color system and assets
├── Typography.swift          // Typography styles and extensions
├── Components.swift          // Reusable UI components
├── HapticsAudio.swift        // Haptic and audio feedback
├── Accessibility.swift       // Accessibility support
└── DesignSystem.swift        // Main design system overview
```

## Testing

The design system includes a comprehensive showcase view (`DesignSystemShowcaseView`) that demonstrates all components, colors, typography, and accessibility features. Access it from the main dashboard to test and verify the design system implementation.
