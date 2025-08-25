# StopWatch Feature Documentation

## Overview

The StopWatch feature provides professional multi-athlete timing capabilities for swimming coaches. It allows simultaneous timing of multiple athletes with advanced analytics, error correction, and performance optimization.

## Key Features

### 1. AthletesGrid
- **Display**: Athlete tiles with abbreviations, lane numbers, and current status
- **Interaction**: 
  - Tap: Stop split for that athlete
  - Long Press: Add split for that athlete
  - Context Menu: Edit athlete, view splits, target pace info
- **Performance**: Optimized for 40+ athletes without scroll lag
- **Accessibility**: VoiceOver support, minimum 48pt hit targets

### 2. Auto-Assignment
- **Current Repeat**: Stops automatically assigned to current repetition
- **Configurable**: Can be disabled in settings
- **Smart Logic**: Handles edge cases and timing conflicts

### 3. Splits Management
- **Configurable Distances**: 25m, 50m, 100m splits
- **Live Pace**: Real-time pace calculation per repetition
- **Target Comparison**: Delta to target pace with color coding
- **Negative Split Detection**: Automatic identification of improving splits

### 4. Analytics
- **Standard Deviation**: Per series consistency measurement
- **Negative Split Analysis**: Count and percentage tracking
- **Heatmap Generation**: Visual performance representation per athlete
- **Improvement Tracking**: Rate of improvement over time

### 5. Error Correction
- **Undo Function**: Last tap reversal within configurable timeout (default: 10s)
- **Manual Edits**: Direct split time modification
- **Confirmation**: Optional deletion confirmations
- **Validation**: Input validation and error handling

## Architecture

### Data Models

#### StopWatchSession
```swift
struct StopWatchSession {
    let id: UUID
    let name: String
    var athletes: [StopWatchAthlete]
    let createdAt: Date
    var duration: TimeInterval
}
```

#### StopWatchAthlete
```swift
struct StopWatchAthlete {
    let id: UUID
    let name: String
    let code: String
    var lane: Int
    let targetPace: Int?
    let notes: String?
    var splits: [StopWatchSplit]
    var currentRepeatIndex: Int
}
```

#### StopWatchSplit
```swift
struct StopWatchSplit {
    let id: UUID
    let splitTime: TimeInterval
    let totalTime: TimeInterval
    let distance: SplitDistance
    let pace: TimeInterval
    let deltaToTarget: TimeInterval?
    let isNegativeSplit: Bool
    let timestamp: Date
}
```

### Manager Class

#### StopWatchManager
- **@MainActor ObservableObject**: Main state management
- **Session Management**: Create, load, save sessions
- **Timer Control**: High-precision timing (0.01s default)
- **Athlete Actions**: Handle taps, long presses, splits
- **Analytics**: Real-time calculations and updates
- **Error Correction**: Undo functionality and manual edits

## User Interface

### Main Views

#### StopWatchView
- **Header**: Session info, settings, analytics buttons
- **Tab Navigation**: Athletes, Timer, Splits views
- **Session Management**: Create/edit sessions
- **Quick Actions**: Undo, add split buttons

#### AthletesGrid
- **Grid Layout**: Configurable columns (3-6 per row)
- **Athlete Tiles**: Code, name, lane, current repeat, last split
- **Visual Feedback**: Selection highlighting, color coding
- **Performance**: LazyVGrid for smooth scrolling

#### SessionEditorView
- **Session Configuration**: Name, athlete selection
- **Athlete Management**: Add, edit, remove athletes
- **Lane Assignment**: Automatic or manual lane assignment
- **Validation**: Input validation and error handling

### Supporting Views

#### AnalyticsView
- **Metrics**: Pace, Consistency, Improvement, Heatmap
- **Charts**: Distribution charts, heatmaps
- **Statistics**: Overall and per-athlete analytics
- **Export**: Data export capabilities

#### StopWatchSettingsView
- **Display**: Grid layout, split distance, timer precision
- **Timer**: Auto-assignment, delta display
- **Audio/Haptics**: Feedback configuration
- **Error Correction**: Undo timeout, manual edits
- **Analytics**: Calculation options
- **Performance**: Optimization settings

## Configuration

### StopWatchConfig
```swift
struct StopWatchConfig {
    var maxAthletesPerRow: Int = 4
    var splitDistance: SplitDistance = .twentyFiveMeters
    var timerPrecision: TimeInterval = 0.01
    var autoAssignToCurrentRepeat: Bool = true
    var showDeltaToTarget: Bool = true
    var audioEnabled: Bool = true
    var hapticEnabled: Bool = true
    var audioVolume: Double = 0.8
    var undoTimeout: TimeInterval = 10.0
    var allowManualEdits: Bool = true
    var confirmDeletions: Bool = true
    var calculateStandardDeviation: Bool = true
    var trackNegativeSplits: Bool = true
    var generateHeatmaps: Bool = true
    var heatmapResolution: Int = 20
    var autoSaveInterval: TimeInterval = 60.0
    var maxSplitsPerAthlete: Int = 100
    var optimizeForLargeGroups: Bool = false
}
```

## Analytics Engine

### Calculations

#### Standard Deviation
```swift
func calculateStandardDeviation(_ times: [TimeInterval]) -> TimeInterval {
    let mean = times.reduce(0, +) / Double(times.count)
    let squaredDifferences = times.map { pow($0 - mean, 2) }
    let variance = squaredDifferences.reduce(0, +) / Double(times.count)
    return sqrt(variance)
}
```

#### Consistency Score
```swift
func calculateConsistencyScore(standardDeviation: TimeInterval, averageTime: TimeInterval) -> Double {
    let coefficientOfVariation = standardDeviation / averageTime
    return max(0, 100 - (coefficientOfVariation * 1000))
}
```

#### Negative Split Detection
```swift
func isNegativeSplit(current: TimeInterval, previous: TimeInterval) -> Bool {
    return current < previous
}
```

### Heatmap Generation
- **Color Coding**: Green (fast) to Red (slow)
- **Normalization**: Relative to athlete's best/worst times
- **Resolution**: Configurable grid density
- **Performance**: Optimized rendering for large datasets

## Performance Optimizations

### Large Group Support
- **Lazy Loading**: Athlete tiles loaded on demand
- **Efficient Updates**: Minimal UI updates during timing
- **Memory Management**: Automatic cleanup of old data
- **Background Processing**: Analytics calculations off main thread

### Timer Precision
- **High Precision**: 0.01s default, configurable to 0.1s or 1s
- **Efficient Updates**: Optimized timer callbacks
- **Drift Correction**: Automatic time drift compensation

## Accessibility

### VoiceOver Support
- **Labels**: Descriptive labels for all UI elements
- **Values**: Current state and timing information
- **Hints**: Action instructions for complex interactions
- **Navigation**: Logical tab order and grouping

### Dynamic Type
- **Scalable Text**: All text supports Dynamic Type
- **Layout Adaptation**: UI adjusts to text size changes
- **Minimum Sizes**: Ensures readability at all sizes

### Hit Targets
- **Minimum Size**: 48pt minimum for all interactive elements
- **Spacing**: Adequate spacing between interactive elements
- **Touch Areas**: Generous touch areas for precise timing

## Error Handling

### Input Validation
- **Athlete Data**: Name, code, lane validation
- **Split Times**: Range and format validation
- **Configuration**: Settings validation and bounds checking

### Recovery Mechanisms
- **Undo System**: Configurable timeout for action reversal
- **Manual Correction**: Direct editing of split times
- **Data Integrity**: Automatic backup and recovery

### Edge Cases
- **Empty Sessions**: Graceful handling of no athletes
- **Invalid IDs**: Robust handling of missing athletes
- **Timer States**: Proper state management during errors

## Testing

### Unit Tests
- **Session Management**: Create, load, save operations
- **Timer Control**: Start, stop, reset functionality
- **Athlete Actions**: Tap, long press, split recording
- **Analytics**: Calculation accuracy and edge cases
- **Error Correction**: Undo functionality and timeouts
- **Performance**: Large group handling and memory usage

### UI Tests
- **Navigation**: Tab switching and view transitions
- **Interaction**: Tap, long press, gesture recognition
- **Performance**: Scroll performance with 40+ athletes
- **Accessibility**: VoiceOver navigation and interaction

### Integration Tests
- **Data Flow**: End-to-end session management
- **State Management**: Complex timing scenarios
- **Configuration**: Settings persistence and application

## Future Enhancements

### Planned Features
- **Export Options**: CSV, PDF, Excel export
- **Cloud Sync**: iCloud integration for session backup
- **Advanced Analytics**: Machine learning insights
- **Video Integration**: Split timing with video playback
- **Team Management**: Athlete groups and team analytics

### Performance Improvements
- **GPU Acceleration**: Hardware-accelerated rendering
- **Background Processing**: Enhanced background calculations
- **Memory Optimization**: Further memory usage improvements
- **Battery Optimization**: Power-efficient timing operations

## Usage Examples

### Basic Session Setup
```swift
let manager = StopWatchManager()
let athletes = [
    StopWatchAthlete(name: "John Doe", code: "JD", lane: 1, targetPace: 60),
    StopWatchAthlete(name: "Jane Smith", code: "JS", lane: 2, targetPace: 65)
]
manager.createSession(name: "Morning Practice", athletes: athletes)
```

### Timing Workflow
```swift
// Start timing
manager.startTimer()

// Record splits
manager.tapAthlete(athleteId) // Stop split
manager.longPressAthlete(athleteId) // Add split

// Undo last action
manager.undoLastAction()

// Stop timing
manager.stopTimer()
```

### Analytics Access
```swift
// Get session analytics
let analytics = manager.sessionAnalytics
print("Average pace: \(analytics?.averagePace ?? 0)s/100m")

// Get athlete analytics
let athlete = manager.activeAthletes.first
print("Consistency: \(athlete?.consistencyScore ?? 0)%")
```

## Troubleshooting

### Common Issues

#### Timer Not Starting
- Check if session exists and has athletes
- Verify timer permissions and system time
- Ensure no other timing operations are active

#### Split Not Recording
- Verify timer is running
- Check athlete ID validity
- Ensure sufficient time has elapsed since last split

#### Performance Issues
- Reduce number of athletes per row
- Enable large group optimization
- Check device memory and CPU usage

#### Analytics Not Updating
- Verify analytics calculations are enabled
- Check for sufficient data points
- Ensure background processing is not blocked

### Debug Information
- **Logging**: Comprehensive logging for debugging
- **State Inspection**: Current state information
- **Performance Metrics**: Timing and memory usage
- **Error Reporting**: Detailed error information

## API Reference

### StopWatchManager Methods

#### Session Management
- `createSession(name:athletes:)` - Create new session
- `loadSession(_:)` - Load existing session
- `saveSession()` - Save current session
- `clearSession()` - Clear current session

#### Timer Control
- `startTimer()` - Start timing
- `stopTimer()` - Stop timing
- `resetTimer()` - Reset timer to zero
- `pauseTimer()` - Pause timing
- `resumeTimer()` - Resume timing

#### Athlete Actions
- `tapAthlete(_:)` - Record split for athlete
- `longPressAthlete(_:)` - Add split for athlete
- `selectAthlete(_:)` - Select athlete for operations
- `editAthlete(_:)` - Edit athlete information

#### Error Correction
- `undoLastAction()` - Undo last action
- `editSplit(splitId:newTime:)` - Edit split time
- `deleteSplit(_:)` - Delete split
- `canUndo` - Check if undo is available

#### Analytics
- `calculateAnalytics()` - Calculate session analytics
- `generateHeatmap(for:)` - Generate heatmap for athlete
- `exportData()` - Export session data
- `sessionAnalytics` - Access current analytics

### Configuration Properties
- `config` - Access and modify configuration
- `state` - Current timer and session state
- `currentSession` - Current session data
- `activeAthletes` - Currently active athletes

## Conclusion

The StopWatch feature provides a comprehensive solution for professional swimming timing with advanced analytics and error correction. Its modular architecture, performance optimizations, and accessibility features make it suitable for both individual coaches and large training facilities.

The feature is designed to be reliable, accurate, and user-friendly while providing the depth of analysis needed for serious training programs. Continuous improvement and user feedback drive ongoing enhancements and refinements.
