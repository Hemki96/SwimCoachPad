# TrainingClock Feature Documentation

## Overview

The TrainingClock is a comprehensive interval training system designed for professional swimming coaching. It provides advanced timer functionality with multi-group support, real-time adjustments, and comprehensive accessibility features.

## Architecture

### Core Components

#### 1. TrainingClockManager
- **Location**: `SwimCoachPad/Features/TrainingClock/TrainingClockManager.swift`
- **Purpose**: Central state management and timer logic
- **Key Features**:
  - Session management (create, load, save)
  - Timer control (start, pause, resume, stop, skip)
  - Multi-group support with independent intervals
  - Real-time interval adjustments
  - Event tracking and logging
  - Auto-save functionality

#### 2. Training Models
- **Location**: `SwimCoachPad/Core/Models/TrainingModels.swift`
- **Components**:
  - `TrainingSession`: Complete training session with series and groups
  - `TrainingSeries`: Individual training series with repeats and timing
  - `TrainingGroup`: Group configuration for multi-group training
  - `TimerEvent`: Event tracking for analytics
  - `TrainingConfig`: Configuration settings

#### 3. UI Components

##### BigClockView
- **Location**: `SwimCoachPad/Features/TrainingClock/BigClockView.swift`
- **Features**:
  - Large timer display with color coding (green/yellow/red)
  - Repeat counter (Wdh-Zähler)
  - Series information display
  - Progress indicators
  - Pulse animations for countdown
  - Comprehensive accessibility support

##### TrainingControls
- **Location**: `SwimCoachPad/Features/TrainingClock/TrainingControls.swift`
- **Features**:
  - Start/Pause/Resume/Stop controls
  - Skip functionality
  - Interval adjustment (+5s/-5s)
  - Settings access
  - Auto-save indicator

##### SeriesEditor
- **Location**: `SwimCoachPad/Features/TrainingClock/SeriesEditor.swift`
- **Features**:
  - Series creation and editing
  - Parameter configuration (repeats, interval, target pace, rest time)
  - Real-time preview
  - Validation

##### MultiTimerView
- **Location**: `SwimCoachPad/Features/TrainingClock/MultiTimerView.swift`
- **Features**:
  - Multi-group support with tabs/chips
  - Group-specific controls
  - Parallel timer management
  - Group switching during training

## Key Features

### 1. SeriesEditor
- **Repeats**: Configure number of repetitions
- **Interval**: Set interval timing in seconds
- **Label**: Descriptive series name
- **Target Pace**: Optional target pace for performance tracking
- **Rest Time**: Optional rest periods between intervals
- **Real-time Preview**: Live preview of series configuration

### 2. BigClockView
- **Large Timer Display**: Prominent countdown timer
- **Color Coding**:
  - Green: >70% time remaining
  - Yellow: 30-70% time remaining
  - Red: <30% time remaining
- **Repeat Counter**: Shows current repeat (e.g., "3/8")
- **Audio Feedback**: 5-second and 0-second countdown sounds
- **Pulse Animation**: Visual feedback during countdown

### 3. Controls
- **Start/Pause/Resume**: Full timer control
- **Skip**: Skip to next repeat or series
- **Interval Adjustment**: +5s/-5s adjustments (applies to next repeat)
- **Auto-save**: Automatic session saving
- **Settings**: Audio, haptic, and configuration options

### 4. MultiTimer
- **Parallel Groups**: Support for multiple groups (A/B)
- **Independent Intervals**: Each group can have different timing
- **Tab Navigation**: Easy switching between groups
- **Group Management**: Add, edit, delete groups
- **Real-time Switching**: Switch groups during active training

## Timer States and Phases

### Training States
- `idle`: No active session
- `running`: Timer is active
- `paused`: Timer is paused
- `completed`: Session finished

### Timer Phases
- `work`: Active training interval
- `rest`: Rest period (if configured)
- `interval`: Interval between repeats

## Audio and Haptic Feedback

### Audio Events
- **Start Beep**: When training begins
- **5-Second Countdown**: Warning sound at 5 seconds remaining
- **Goal Reached**: Success sound at 0 seconds
- **Configurable**: Can be disabled in settings

### Haptic Feedback
- **Light**: For minor interactions
- **Medium**: For pause/resume
- **Heavy**: For session completion
- **Success/Warning**: For timer events

## Accessibility Features

### VoiceOver Support
- **Timer Labels**: "Time remaining: 2 minutes 30 seconds"
- **Repeat Counter**: "Repeat 3 of 8"
- **Series Information**: "Current series: Warm-up"
- **State Indicators**: "Training status: Running"
- **Control Hints**: "Double tap to start timer"

### Dynamic Type Support
- All text scales with system font size
- Minimum hit targets of 48pt
- High contrast support

### Navigation
- Full keyboard navigation support
- VoiceOver rotor integration
- Logical tab order

## Configuration Options

### TrainingConfig
```swift
struct TrainingConfig {
    var autoSave: Bool = true
    var audioEnabled: Bool = true
    var hapticEnabled: Bool = true
    var countdownEnabled: Bool = true
    var intervalAdjustment: Int = 5
}
```

### Settings
- **Audio Feedback**: Toggle all audio sounds
- **Haptic Feedback**: Toggle vibration feedback
- **Countdown Sounds**: Toggle 5s/0s countdown
- **Auto-save**: Automatic session persistence
- **Interval Adjustment**: Configure adjustment step size

## Usage Examples

### Basic Training Session
```swift
// Create a simple training session
let series = [
    TrainingSeries(label: "Warm-up", repeats: 4, intervalSec: 60),
    TrainingSeries(label: "Main Set", repeats: 8, intervalSec: 90, restSec: 30)
]

let session = TrainingSession(name: "Morning Training", series: series)
clockManager.loadSession(session)
```

### Multi-Group Training
```swift
// Create groups with different intervals
let groups = [
    TrainingGroup(name: "Group A", intervalSec: 60),
    TrainingGroup(name: "Group B", intervalSec: 75)
]

let session = TrainingSession(
    name: "Multi-Group Training",
    series: series,
    groups: groups
)
```

### Real-time Adjustments
```swift
// Adjust interval during training
clockManager.adjustInterval(10)  // +10 seconds
clockManager.adjustInterval(-5)  // -5 seconds

// Skip current repeat
clockManager.skip()

// Switch groups
clockManager.switchGroup(1)
```

## Event Tracking

### TimerEvent Types
- `start`: Training session started
- `pause`: Timer paused
- `resume`: Timer resumed
- `skip`: Repeat/series skipped
- `complete`: Session completed
- `intervalStart`: New interval started
- `restStart`: Rest period started
- `workStart`: Work period started
- `countdown5`: 5-second countdown
- `countdown0`: 0-second countdown

### Event Data
```swift
struct TimerEvent {
    let type: TimerEventType
    let timestamp: Date
    let groupIndex: Int?
    let seriesIndex: Int?
    let repeatIndex: Int?
}
```

## Unit Testing

### Test Coverage
- **Location**: `SwimCoachPadTests/TrainingClockTests.swift`
- **Test Categories**:
  - Session management
  - Timer control and stability
  - On-the-fly changes
  - Multi-group functionality
  - Phase transitions
  - Color coding
  - Event tracking
  - Configuration
  - Edge cases

### Key Test Scenarios
- Timer accuracy and consistency
- Interval adjustments during training
- Group switching with active timers
- Phase transitions (work → rest → interval)
- Multi-group parallel operation
- Event tracking accuracy
- Configuration persistence

## Integration

### ContentView Integration
The TrainingClock is integrated into the main ContentView as a quick action card:
```swift
NavigationLink(destination: TrainingClockView()) {
    QuickActionCard(
        icon: "stopwatch",
        title: "Training Clock",
        subtitle: "Professional interval training",
        color: .interactivePrimary
    )
}
```

### Design System Integration
- Uses design system colors, typography, and components
- Consistent spacing and layout
- Accessibility modifiers
- Haptic and audio feedback integration

## Performance Considerations

### Timer Accuracy
- 1-second precision for main timer
- 0.1-second updates for smooth animations
- Proper pause/resume time tracking
- Background timer handling

### Memory Management
- Weak references in timer closures
- Proper cleanup of timers
- Efficient state updates
- Minimal memory footprint

### Battery Optimization
- Efficient timer implementation
- Minimal background processing
- Smart audio/haptic usage
- Auto-save debouncing

## Future Enhancements

### Planned Features
- **Cloud Sync**: Session synchronization across devices
- **Analytics**: Performance tracking and statistics
- **Custom Audio**: User-defined countdown sounds
- **Advanced Scheduling**: Recurring training sessions
- **Export/Import**: Session sharing and backup
- **Coach Mode**: Remote session control
- **Integration**: Apple Health and other fitness apps

### Technical Improvements
- **Background Processing**: Extended background timer support
- **Offline Mode**: Full functionality without network
- **Performance Optimization**: Reduced battery usage
- **Accessibility Enhancements**: Additional VoiceOver features
- **Internationalization**: Multi-language support

## Troubleshooting

### Common Issues
1. **Timer Drift**: Ensure proper pause/resume handling
2. **Audio Not Playing**: Check device volume and settings
3. **Haptics Not Working**: Verify haptic feedback is enabled
4. **Group Switching Issues**: Ensure proper state management
5. **Auto-save Failures**: Check storage permissions

### Debug Information
- Event logging for troubleshooting
- State validation
- Performance metrics
- Error handling and recovery

## Conclusion

The TrainingClock feature provides a comprehensive, professional-grade interval training system with advanced features, excellent accessibility, and robust testing. It serves as the foundation for professional swimming coaching applications while maintaining ease of use and reliability.
