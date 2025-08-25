# MeetMode Feature Documentation

## Overview

The **MeetMode** feature provides comprehensive meet management and competition timing for swimming competitions. It enables coaches and officials to set up meets, manage events and heats, time races with split tracking, and maintain athlete performance history with personal best tracking.

## Key Features

### 🏊‍♂️ **Meet Setup**
- **Meet Creation**: Create meets with name, date, location, and pool configuration
- **Event Management**: Define events with distance, stroke, and order
- **Heat Organization**: Create heats with lane assignments and athlete placement
- **Athlete Database**: Manage athlete profiles with personal best tracking

### ⏱️ **Competition Timing**
- **Multi-Lane Timing**: Simultaneous timing for up to 8 lanes
- **Split Tracking**: Record splits at configurable distances (25m, 50m, 100m, etc.)
- **Audio/Haptic Feedback**: Start signals and split notifications
- **Real-time Display**: Large timer display with lane status

### 📊 **Results & Analytics**
- **Result Management**: Complete race results with splits and pace calculations
- **Personal Best Detection**: Automatic PB recognition and updates
- **Performance History**: Track athlete progress over time
- **Meet Statistics**: Comprehensive meet overview and statistics

### 🔍 **History & Filtering**
- **Athlete History**: View individual athlete performance history
- **Meet Archives**: Access historical meet data and results
- **Filtering Options**: Filter by athlete, distance, stroke, and date range
- **PB Tracking**: Monitor personal best progression

## Architecture

### Core Models

```swift
// Meet hierarchy
Meet
├── MeetEvent (distance, stroke, order)
    ├── MeetHeat (number, lanes)
        ├── MeetLane (number, athlete, result)
            ├── MeetAthlete (name, code, year, personalBests)
            └── MeetResult (startTime, endTime, splits, status)
                └── MeetSplit (distance, time, splitTime, pace)
```

### Key Components

1. **MeetModeManager**: Central business logic controller
2. **MeetModeView**: Main UI orchestrator with tab navigation
3. **Editor Views**: Meet, Event, Heat, and Athlete creation/editing
4. **Timing Interface**: Real-time timing with lane grid
5. **Results Display**: Comprehensive result presentation

### State Management

```swift
struct MeetModeState {
    var currentMeet: Meet?
    var currentEvent: MeetEvent?
    var currentHeat: MeetHeat?
    var activeLanes: [MeetLane]
    var isTiming: Bool
    var startTime: Date?
    var currentTime: TimeInterval
    var selectedLaneId: UUID?
    var splitDistances: [Int]
    var showResults: Bool
}
```

## Usage Guide

### Setting Up a Meet

1. **Create Meet**
   - Navigate to MeetMode
   - Tap "Create Meet"
   - Enter meet name, date, location, and pool length
   - Confirm creation

2. **Add Events**
   - Select the meet
   - Tap "Add Event"
   - Choose distance (25m-1500m)
   - Select stroke (Freestyle, Backstroke, Breaststroke, Butterfly, IM, Relays)
   - Set event order

3. **Create Heats**
   - Select an event
   - Tap "Add Heat"
   - Set heat number and number of lanes
   - Assign athletes to lanes

4. **Add Athletes**
   - Navigate to History tab
   - Tap "Add Athlete"
   - Enter name, code, and birth year
   - Athletes are available for lane assignment

### Running a Race

1. **Select Heat**
   - Choose the heat to time
   - Verify lane assignments

2. **Start Timing**
   - Tap "Start" button
   - Audio/haptic feedback confirms start
   - Timer begins for all active lanes

3. **Record Splits**
   - Select a lane by tapping
   - Tap "Add Split" at appropriate distances
   - Splits are automatically calculated and stored

4. **Finish Race**
   - Tap "Stop" when all athletes finish
   - Results are automatically finalized
   - Personal bests are checked and updated

### Viewing Results

1. **Immediate Results**
   - Tap "Show Results" after race completion
   - View total times, splits, and pace for each lane
   - Personal best indicators are shown

2. **Detailed Analysis**
   - Tap on individual results for detailed view
   - See split breakdowns and pace calculations
   - Compare with previous performances

3. **Historical Data**
   - Navigate to History tab
   - View athlete performance history
   - Track personal best progression

## Technical Implementation

### Timer Precision

- **High Precision**: 0.01-second accuracy for competition timing
- **Real-time Updates**: Timer updates every 0.01 seconds during active timing
- **Split Accuracy**: Precise split recording with cumulative and segment times

### Split Calculations

```swift
// Split time calculation
let splitTime = currentTime - previousSplitTime
let pace = (splitTime / distance) * 100 // seconds per 100m

// Example: 30 seconds for 50m = 60 seconds per 100m pace
```

### Personal Best Detection

```swift
func checkPersonalBest(for result: MeetResult, athlete: MeetAthlete, event: MeetEvent) -> Bool {
    let existingPB = athlete.personalBests.first { pb in
        pb.distance == event.distance && pb.stroke == event.stroke
    }
    
    if let existingPB = existingPB {
        return result.totalTime < existingPB.time
    } else {
        return true // First time for this distance/stroke
    }
}
```

### Split Distance Configuration

Split distances are automatically configured based on event distance:

- **100m and below**: 25m, 50m, 100m
- **200m**: 50m, 100m, 150m, 200m
- **400m**: 100m, 200m, 300m, 400m
- **800m**: 200m, 400m, 600m, 800m
- **1500m**: 400m, 800m, 1200m, 1500m

## UI Components

### Main Interface

- **Tab Navigation**: Setup, Timing, Results, History
- **Header**: Current meet information and quick actions
- **Content Area**: Tab-specific content with appropriate layouts

### Timing Interface

- **Large Timer Display**: Prominent time display with status indicators
- **Lane Grid**: 4-column grid showing lane status and athlete information
- **Control Panel**: Start/Stop, Add Split, and Results buttons
- **Lane Selection**: Visual feedback for selected lanes

### Results Display

- **Result Cards**: Individual lane results with key metrics
- **Split Details**: Comprehensive split breakdown with pace calculations
- **Personal Best Indicators**: Visual indicators for new PBs
- **Performance Comparison**: Comparison with previous bests

## Configuration Options

### Timing Settings

- **Audio Feedback**: Enable/disable start signals and split notifications
- **Haptic Feedback**: Vibration feedback for timing events
- **Timer Precision**: Configure timing accuracy (0.01s default)
- **Auto PB Detection**: Automatic personal best recognition

### Display Settings

- **Show Pace Calculations**: Display pace per 100m
- **Show Negative Split Indicators**: Highlight negative splits
- **Max Athletes Per Row**: Configure lane grid layout
- **Result History Limit**: Control historical data retention

## Performance Considerations

### Memory Management

- **Lazy Loading**: Athlete history loaded on demand
- **Result Caching**: Recent results cached for quick access
- **Efficient Updates**: Minimal UI updates during timing

### Timer Stability

- **High Precision Timer**: 0.01-second accuracy maintained
- **Background Processing**: Timer continues during UI updates
- **Error Handling**: Graceful handling of timing interruptions

### Multi-Lane Performance

- **Concurrent Timing**: All lanes timed simultaneously
- **Split Management**: Efficient split recording for multiple lanes
- **UI Responsiveness**: Smooth interface during active timing

## Testing

### Unit Tests

The MeetMode feature includes comprehensive unit tests covering:

- **Meet Management**: Creation, selection, and modification
- **Event Management**: Event creation and configuration
- **Heat Management**: Heat setup and lane assignments
- **Timing Logic**: Start, stop, and split recording
- **Personal Best Detection**: PB checking and updating
- **Split Calculations**: Accurate split time and pace calculations
- **State Management**: Proper state transitions and validation

### Test Coverage

- **Timer Accuracy**: Verify 0.01-second precision
- **Split Mapping**: Ensure splits correctly map to end times
- **PB Recognition**: Test personal best detection logic
- **Multi-Lane Performance**: Verify concurrent timing accuracy
- **Edge Cases**: Handle unusual timing scenarios

## Accessibility

### VoiceOver Support

- **Lane Descriptions**: Clear descriptions of lane status and athletes
- **Timer Announcements**: VoiceOver announces timing events
- **Result Navigation**: Easy navigation through result details
- **Button Labels**: Descriptive labels for all interactive elements

### Visual Accessibility

- **High Contrast**: Support for high contrast mode
- **Dynamic Type**: Scalable text sizes
- **Color Coding**: Semantic colors for status indicators
- **Minimum Hit Targets**: 48pt minimum touch targets

### Haptic Feedback

- **Start Signal**: Distinct haptic pattern for race start
- **Split Recording**: Light haptic feedback for splits
- **Finish Signal**: Heavy haptic feedback for race completion
- **Error Feedback**: Haptic feedback for timing errors

## Future Enhancements

### Planned Features

- **Relay Support**: Enhanced relay timing and baton exchange tracking
- **Video Integration**: Synchronize timing with video recordings
- **Export Options**: Export results to various formats (PDF, CSV, etc.)
- **Cloud Sync**: Synchronize meet data across devices
- **Advanced Analytics**: Detailed performance analytics and trends

### Performance Improvements

- **Offline Support**: Full functionality without internet connection
- **Battery Optimization**: Extended battery life during long meets
- **Real-time Collaboration**: Multiple devices timing simultaneously
- **Advanced Filtering**: More sophisticated result filtering options

## Troubleshooting

### Common Issues

1. **Timer Not Starting**
   - Verify heat has assigned athletes
   - Check audio/haptic settings
   - Ensure device is not in silent mode

2. **Split Recording Issues**
   - Verify lane is selected before adding split
   - Check split distance configuration
   - Ensure timing is active

3. **Personal Best Not Detected**
   - Verify athlete is correctly assigned to lane
   - Check event distance and stroke match
   - Review PB detection settings

4. **Performance Issues**
   - Reduce number of concurrent lanes
   - Close other apps to free memory
   - Restart app if issues persist

### Error Handling

- **Timing Interruptions**: Graceful recovery from timing interruptions
- **Data Validation**: Comprehensive input validation
- **State Recovery**: Automatic state recovery after errors
- **User Feedback**: Clear error messages and recovery instructions

## Conclusion

The MeetMode feature provides a comprehensive solution for swimming meet management and competition timing. With its intuitive interface, high-precision timing, and extensive result tracking, it serves as a complete tool for coaches, officials, and athletes to manage competitive swimming events effectively.

The modular architecture ensures maintainability and extensibility, while the comprehensive testing ensures reliability and accuracy for competition use. The accessibility features make the app usable by all users, regardless of their abilities or preferences.
