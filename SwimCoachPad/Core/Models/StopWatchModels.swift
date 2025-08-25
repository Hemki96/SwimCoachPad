import Foundation

// MARK: - StopWatch Models

struct StopWatchSession: Identifiable, Codable {
    let id: UUID
    var name: String
    var date: Date
    var athletes: [StopWatchAthlete]
    var series: [StopWatchSeries]
    var currentSeriesIndex: Int
    var isActive: Bool
    var startTime: Date?
    var endTime: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        date: Date = Date(),
        athletes: [StopWatchAthlete] = [],
        series: [StopWatchSeries] = []
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.athletes = athletes
        self.series = series
        self.currentSeriesIndex = 0
        self.isActive = false
        self.startTime = nil
        self.endTime = nil
    }
}

struct StopWatchAthlete: Identifiable, Codable {
    let id: UUID
    var name: String
    var code: String
    var lane: Int
    var isActive: Bool
    var currentRepeatIndex: Int
    var splits: [StopWatchSplit]
    var targetPace: Int? // seconds per 100m
    var notes: String?
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        lane: Int,
        targetPace: Int? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.code = code
        self.lane = lane
        self.isActive = true
        self.currentRepeatIndex = 0
        self.splits = []
        self.targetPace = targetPace
        self.notes = notes
    }
}

struct StopWatchSeries: Identifiable, Codable {
    let id: UUID
    var label: String
    var repeats: Int
    var splitDistance: SplitDistance
    var order: Int
    
    init(
        id: UUID = UUID(),
        label: String,
        repeats: Int,
        splitDistance: SplitDistance,
        order: Int = 0
    ) {
        self.id = id
        self.label = label
        self.repeats = repeats
        self.splitDistance = splitDistance
        self.order = order
    }
}

struct StopWatchSplit: Identifiable, Codable {
    let id: UUID
    var seriesIndex: Int
    var repeatIndex: Int
    var splitTime: TimeInterval
    var totalTime: TimeInterval
    var pace: Double // seconds per 100m
    var deltaToTarget: Double? // difference from target pace
    var timestamp: Date
    var isNegativeSplit: Bool
    var notes: String?
    
    init(
        id: UUID = UUID(),
        seriesIndex: Int,
        repeatIndex: Int,
        splitTime: TimeInterval,
        totalTime: TimeInterval,
        pace: Double,
        deltaToTarget: Double? = nil,
        timestamp: Date = Date(),
        isNegativeSplit: Bool = false,
        notes: String? = nil
    ) {
        self.id = id
        self.seriesIndex = seriesIndex
        self.repeatIndex = repeatIndex
        self.splitTime = splitTime
        self.totalTime = totalTime
        self.pace = pace
        self.deltaToTarget = deltaToTarget
        self.timestamp = timestamp
        self.isNegativeSplit = isNegativeSplit
        self.notes = notes
    }
}

// MARK: - Enums

enum SplitDistance: Int, CaseIterable, Codable {
    case twentyFive = 25
    case fifty = 50
    case hundred = 100
    
    var displayName: String {
        switch self {
        case .twentyFive: return "25m"
        case .fifty: return "50m"
        case .hundred: return "100m"
        }
    }
    
    var paceMultiplier: Double {
        switch self {
        case .twentyFive: return 4.0
        case .fifty: return 2.0
        case .hundred: return 1.0
        }
    }
}

enum StopWatchAction {
    case start
    case stop
    case split
    case undo
    case edit
}

// MARK: - Analytics Models

struct AthleteAnalytics {
    let athleteId: UUID
    let seriesIndex: Int
    let standardDeviation: Double
    let averagePace: Double
    let bestPace: Double
    let worstPace: Double
    let negativeSplitCount: Int
    let totalSplits: Int
    let consistencyScore: Double // 0-100
}

struct HeatmapData {
    let athleteId: UUID
    let seriesIndex: Int
    let repeatIndex: Int
    let pace: Double
    let color: HeatmapColor
}

enum HeatmapColor {
    case excellent // Green
    case good // Yellow
    case poor // Red
    
    var color: String {
        switch self {
        case .excellent: return "success"
        case .good: return "warning"
        case .poor: return "danger"
        }
    }
}

// MARK: - StopWatch State

struct StopWatchState {
    var isRunning: Bool = false
    var startTime: Date?
    var currentTime: TimeInterval = 0
    var lastSplitTime: TimeInterval = 0
    var selectedAthleteId: UUID?
    var undoStack: [StopWatchAction] = []
    var errorCorrectionMode: Bool = false
    var currentRepeatIndex: Int = 0
    
    var canUndo: Bool {
        return !undoStack.isEmpty
    }
}

// MARK: - Configuration

struct StopWatchConfig {
    var autoAssignToCurrentRepeat: Bool = true
    var undoTimeout: TimeInterval = 10.0 // seconds
    var defaultSplitDistance: SplitDistance = .fifty
    var showPaceCalculations: Bool = true
    var showNegativeSplitIndicators: Bool = true
    var enableHapticFeedback: Bool = true
    var enableAudioFeedback: Bool = true
    var hapticEnabled: Bool = true
    var maxAthletesPerRow: Int = 4
    var gridSpacing: CGFloat = 12.0
    
    // Additional settings
    var timerPrecision: Double = 0.01
    var showDeltaToTarget: Bool = true
    var colorCodeDeltas: Bool = true
    var confirmDeletions: Bool = true
    var validateSplitSums: Bool = true
    var splitTolerance: Double = 0.05
    var startStopBeeps: Bool = true
    var splitBeeps: Bool = true
    var autoSaveSessions: Bool = true
    var autoSaveInterval: TimeInterval = 30.0
    var backgroundTimer: Bool = true
    var optimizeForLargeGroups: Bool = false
    var calculateVariance: Bool = true
    var detectNegativeSplits: Bool = true
    var generateHeatmaps: Bool = true
    var heatmapThresholds: HeatmapThresholds = .standard
    var voiceOverAnnouncements: Bool = true
    var largeHitTargets: Bool = true
    var highContrastMode: Bool = false
    var reduceMotion: Bool = false
}

enum HeatmapThresholds: String, CaseIterable {
    case conservative = "conservative"
    case standard = "standard"
    case aggressive = "aggressive"
}

// MARK: - Extensions

extension StopWatchAthlete {
    var displayName: String {
        return "\(code) - \(name)"
    }
    
    var currentSeries: StopWatchSeries? {
        // This would be provided by the session context
        return nil
    }
    
    var currentSplit: StopWatchSplit? {
        return splits.last
    }
    
    var totalSplits: Int {
        return splits.count
    }
    
    var averagePace: Double {
        guard !splits.isEmpty else { return 0 }
        let totalPace = splits.reduce(0) { $0 + $1.pace }
        return totalPace / Double(splits.count)
    }
    
    var bestPace: Double {
        return splits.map { $0.pace }.min() ?? 0
    }
    
    var worstPace: Double {
        return splits.map { $0.pace }.max() ?? 0
    }
    
    var standardDeviation: Double {
        guard splits.count > 1 else { return 0 }
        let mean = averagePace
        let squaredDifferences = splits.map { pow($0.pace - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(splits.count - 1)
        return sqrt(variance)
    }
    
    var negativeSplitCount: Int {
        return splits.filter { $0.isNegativeSplit }.count
    }
    
    var consistencyScore: Double {
        guard !splits.isEmpty else { return 0 }
        let sd = standardDeviation
        let avg = averagePace
        guard avg > 0 else { return 0 }
        
        // Calculate consistency score (0-100)
        // Lower standard deviation = higher consistency
        let coefficientOfVariation = sd / avg
        let score = max(0, 100 - (coefficientOfVariation * 100))
        return min(100, score)
    }
}

extension StopWatchSplit {
    var formattedSplitTime: String {
        let minutes = Int(splitTime) / 60
        let seconds = Int(splitTime) % 60
        let hundredths = Int((splitTime.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
    
    var formattedTotalTime: String {
        let minutes = Int(totalTime) / 60
        let seconds = Int(totalTime) % 60
        let hundredths = Int((totalTime.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
    
    var formattedPace: String {
        let paceMinutes = Int(pace) / 60
        let paceSeconds = Int(pace) % 60
        let paceHundredths = Int((pace.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", paceMinutes, paceSeconds, paceHundredths)
    }
    
    var deltaToTargetFormatted: String? {
        guard let delta = deltaToTarget else { return nil }
        let sign = delta >= 0 ? "+" : ""
        let absDelta = abs(delta)
        let minutes = Int(absDelta) / 60
        let seconds = Int(absDelta) % 60
        let hundredths = Int((absDelta.truncatingRemainder(dividingBy: 1)) * 100)
        return "\(sign)\(String(format: "%02d:%02d.%02d", minutes, seconds, hundredths))"
    }
}
