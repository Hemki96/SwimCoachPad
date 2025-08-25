import Foundation

// MARK: - Training Models

struct TrainingSeries: Identifiable, Codable {
    let id: UUID
    var label: String
    var repeats: Int
    var intervalSec: Int
    var targetPaceSec: Int?
    var restSec: Int?
    var order: Int
    
    init(
        id: UUID = UUID(),
        label: String,
        repeats: Int,
        intervalSec: Int,
        targetPaceSec: Int? = nil,
        restSec: Int? = nil,
        order: Int = 0
    ) {
        self.id = id
        self.label = label
        self.repeats = repeats
        self.intervalSec = intervalSec
        self.targetPaceSec = targetPaceSec
        self.restSec = restSec
        self.order = order
    }
}

struct TrainingSession: Identifiable, Codable {
    let id: UUID
    var name: String
    var date: Date
    var series: [TrainingSeries]
    var groups: [TrainingGroup]
    var isActive: Bool
    var currentGroupIndex: Int
    var currentSeriesIndex: Int
    var currentRepeatIndex: Int
    var startTime: Date?
    var pauseTime: Date?
    var totalPausedTime: TimeInterval
    
    init(
        id: UUID = UUID(),
        name: String,
        date: Date = Date(),
        series: [TrainingSeries] = [],
        groups: [TrainingGroup] = []
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.series = series
        self.groups = groups
        self.isActive = false
        self.currentGroupIndex = 0
        self.currentSeriesIndex = 0
        self.currentRepeatIndex = 0
        self.startTime = nil
        self.pauseTime = nil
        self.totalPausedTime = 0
    }
}

struct TrainingGroup: Identifiable, Codable {
    let id: UUID
    var name: String
    var intervalSec: Int
    var description: String
    var isActive: Bool
    var currentSeriesIndex: Int
    var currentRepeatIndex: Int
    var startTime: Date?
    var pauseTime: Date?
    var totalPausedTime: TimeInterval
    
    init(
        id: UUID = UUID(),
        name: String,
        intervalSec: Int,
        description: String = "",
        isActive: Bool = false
    ) {
        self.id = id
        self.name = name
        self.intervalSec = intervalSec
        self.description = description
        self.isActive = isActive
        self.currentSeriesIndex = 0
        self.currentRepeatIndex = 0
        self.startTime = nil
        self.pauseTime = nil
        self.totalPausedTime = 0
    }
}

// MARK: - Training States

enum TrainingState {
    case idle
    case running
    case paused
    case completed
}

enum TimerPhase: String, CaseIterable {
    case work = "work"
    case rest = "rest"
    case interval = "interval"
    case warning = "warning"
    case critical = "critical"
    
    var description: String {
        switch self {
        case .work: return "Arbeitsphase"
        case .rest: return "Pause"
        case .interval: return "Intervall"
        case .warning: return "Vorwarnung"
        case .critical: return "Kritisch"
        }
    }
}

enum TimerColor {
    case green
    case yellow
    case red
    
    var color: String {
        switch self {
        case .green: return "success"
        case .yellow: return "warning"
        case .red: return "danger"
        }
    }
}

// MARK: - Timer Events

struct TimerEvent {
    let type: TimerEventType
    let timestamp: Date
    let groupIndex: Int?
    let seriesIndex: Int?
    let repeatIndex: Int?
    let description: String?
    
    enum TimerEventType {
        case start
        case pause
        case resume
        case skip
        case complete
        case intervalStart
        case restStart
        case workStart
        case countdown5
        case countdown0
        case phaseChange
        case intervalAdjustment
        case skipRepeat
        case seriesComplete
    }
    
    init(type: TimerEventType, timestamp: Date, groupIndex: Int? = nil, seriesIndex: Int? = nil, repeatIndex: Int? = nil, description: String? = nil) {
        self.type = type
        self.timestamp = timestamp
        self.groupIndex = groupIndex
        self.seriesIndex = seriesIndex
        self.repeatIndex = repeatIndex
        self.description = description
    }
}

// MARK: - Training Configuration

struct TrainingConfig {
    var autoSave: Bool = true
    var audioEnabled: Bool = true
    var hapticEnabled: Bool = true
    var countdownEnabled: Bool = true
    var intervalAdjustment: Int = 5 // seconds for +5s/-5s
    var audioVolume: Double = 0.8
    var warningAt5s = true
    var warningAt3s = true
    var criticalWarning = true
    var alwaysOnDisplay = false
    var orientationLock = true
    var preciseTimer = true
}
