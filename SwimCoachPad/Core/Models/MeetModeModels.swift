import Foundation

// MARK: - Core Meet Models

struct MeetModeMeet: Identifiable, Codable {
    let id: UUID
    var name: String
    var date: Date
    var location: String?
    var poolLength: PoolLength
    var events: [MeetEvent]
    var isActive: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        date: Date = Date(),
        location: String? = nil,
        poolLength: PoolLength = .short,
        events: [MeetEvent] = []
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.location = location
        self.poolLength = poolLength
        self.events = events
        self.isActive = false
    }
}

struct MeetEvent: Identifiable, Codable {
    let id: UUID
    var name: String
    var distance: Int // in meters
    var stroke: Stroke
    var heats: [MeetHeat]
    var order: Int
    
    init(
        id: UUID = UUID(),
        name: String,
        distance: Int,
        stroke: Stroke,
        heats: [MeetHeat] = [],
        order: Int = 0
    ) {
        self.id = id
        self.name = name
        self.distance = distance
        self.stroke = stroke
        self.heats = heats
        self.order = order
    }
}

struct MeetHeat: Identifiable, Codable {
    let id: UUID
    var number: Int
    var lanes: [MeetLane]
    var isActive: Bool
    
    init(
        id: UUID = UUID(),
        number: Int,
        lanes: [MeetLane] = []
    ) {
        self.id = id
        self.number = number
        self.lanes = lanes
        self.isActive = false
    }
}

struct MeetLane: Identifiable, Codable {
    let id: UUID
    var number: Int
    var athlete: MeetAthlete?
    var result: MeetResult?
    var isActive: Bool
    
    init(
        id: UUID = UUID(),
        number: Int,
        athlete: MeetAthlete? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.number = number
        self.athlete = athlete
        self.result = nil
        self.isActive = isActive
    }
}

struct MeetAthlete: Identifiable, Codable {
    let id: UUID
    var name: String
    var code: String
    var year: Int?
    var personalBests: [PersonalBest]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        year: Int? = nil,
        personalBests: [PersonalBest] = []
    ) {
        self.id = id
        self.name = name
        self.code = code
        self.year = year
        self.personalBests = personalBests
    }
}

struct MeetResult: Identifiable, Codable {
    let id: UUID
    var startTime: Date?
    var endTime: Date?
    var splits: [MeetSplit]
    var totalTime: TimeInterval?
    var status: ResultStatus
    
    init(
        id: UUID = UUID(),
        startTime: Date? = nil,
        endTime: Date? = nil,
        splits: [MeetSplit] = [],
        totalTime: TimeInterval? = nil,
        status: ResultStatus = .notStarted
    ) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.splits = splits
        self.totalTime = totalTime
        self.status = status
    }
}

struct MeetSplit: Identifiable, Codable {
    let id: UUID
    var distance: Int // cumulative distance
    var time: TimeInterval
    var splitTime: TimeInterval // time for this segment
    var pace: Double // seconds per 100m
    var notes: String?
    
    init(
        id: UUID = UUID(),
        distance: Int,
        time: TimeInterval,
        splitTime: TimeInterval,
        pace: Double,
        notes: String? = nil
    ) {
        self.id = id
        self.distance = distance
        self.time = time
        self.splitTime = splitTime
        self.pace = pace
        self.notes = notes
    }
}

struct PersonalBest: Identifiable, Codable {
    let id: UUID
    var distance: Int
    var stroke: Stroke
    var time: TimeInterval
    var date: Date
    var meetName: String?
    
    init(
        id: UUID = UUID(),
        distance: Int,
        stroke: Stroke,
        time: TimeInterval,
        date: Date,
        meetName: String? = nil
    ) {
        self.id = id
        self.distance = distance
        self.stroke = stroke
        self.time = time
        self.date = date
        self.meetName = meetName
    }
}

// MARK: - Enums

enum Stroke: String, CaseIterable, Codable {
    case freestyle = "Freestyle"
    case backstroke = "Backstroke"
    case breaststroke = "Breaststroke"
    case butterfly = "Butterfly"
    case individualMedley = "Individual Medley"
    case freestyleRelay = "Freestyle Relay"
    case medleyRelay = "Medley Relay"
    
    var shortName: String {
        switch self {
        case .freestyle: return "Free"
        case .backstroke: return "Back"
        case .breaststroke: return "Breast"
        case .butterfly: return "Fly"
        case .individualMedley: return "IM"
        case .freestyleRelay: return "Free Relay"
        case .medleyRelay: return "Medley Relay"
        }
    }
}

enum ResultStatus: String, CaseIterable, Codable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case finished = "Finished"
    case disqualified = "Disqualified"
    case didNotStart = "Did Not Start"
    
    var color: String {
        switch self {
        case .notStarted: return "neutral"
        case .inProgress: return "warning"
        case .finished: return "success"
        case .disqualified: return "danger"
        case .didNotStart: return "neutral"
        }
    }
}

// MARK: - State Models

struct MeetModeState: Codable {
    var currentMeet: MeetModeMeet?
    var currentEvent: MeetEvent?
    var currentHeat: MeetHeat?
    var activeLanes: [MeetLane]
    var isTiming: Bool
    var startTime: Date?
    var raceStartTime: Date?
    var raceEndTime: Date?
    var currentTime: TimeInterval
    var selectedLaneId: UUID?
    var splitDistances: [Int]
    var showResults: Bool
    
    init() {
        self.currentMeet = nil
        self.currentEvent = nil
        self.currentHeat = nil
        self.activeLanes = []
        self.isTiming = false
        self.startTime = nil
        self.raceStartTime = nil
        self.raceEndTime = nil
        self.currentTime = 0
        self.selectedLaneId = nil
        self.splitDistances = []
        self.showResults = false
    }
}

struct MeetModeConfig: Codable {
    var enableAudioFeedback: Bool
    var enableHapticFeedback: Bool
    var audioVolume: Double
    var splitDistances: [Int]
    var autoCalculatePace: Bool
    var showPersonalBests: Bool
    var enablePBDetection: Bool
    var resultHistoryLimit: Int
    
    init() {
        self.enableAudioFeedback = true
        self.enableHapticFeedback = true
        self.audioVolume = 0.7
        self.splitDistances = [25, 50, 100, 200, 400, 800, 1500]
        self.autoCalculatePace = true
        self.showPersonalBests = true
        self.enablePBDetection = true
        self.resultHistoryLimit = 100
    }
}

// MARK: - Extensions

extension MeetModeMeet {
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    var totalEvents: Int {
        events.count
    }
    
    var totalResults: Int {
        events.flatMap { $0.heats }.flatMap { $0.lanes }.compactMap { $0.result }.count
    }
}

extension MeetEvent {
    var displayName: String {
        "\(distance)m \(stroke.shortName)"
    }
    
    var totalLanes: Int {
        heats.flatMap { $0.lanes }.count
    }
    
    var totalResults: Int {
        heats.flatMap { $0.lanes }.compactMap { $0.result }.count
    }
}

extension MeetHeat {
    var displayName: String {
        "Heat \(number)"
    }
    
    var activeLanes: [MeetLane] {
        lanes.filter { $0.athlete != nil }
    }
    
    var finishedLanes: [MeetLane] {
        lanes.filter { $0.result?.status == .finished }
    }
}

extension MeetLane {
    var displayName: String {
        "Lane \(number)"
    }
    
    var isOccupied: Bool {
        athlete != nil
    }
    
    var isFinished: Bool {
        result?.status == .finished
    }
    
    var isInProgress: Bool {
        result?.status == .inProgress
    }
}

extension MeetResult {
    var formattedTotalTime: String {
        guard let totalTime = totalTime else { return "--:--.--" }
        return formatTime(totalTime)
    }
    
    var formattedStartTime: String {
        guard let startTime = startTime else { return "--:--" }
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        return formatter.string(from: startTime)
    }
    
    var isPersonalBest: Bool {
        // This will be calculated by comparing with athlete's PBs
        false
    }
    
    var pacePer100m: Double? {
        guard let totalTime = totalTime, let lastSplit = splits.last else { return nil }
        return (totalTime / Double(lastSplit.distance)) * 100
    }
    
    var formattedPace: String {
        guard let pace = pacePer100m else { return "--:--" }
        return formatTime(pace)
    }
}

extension MeetSplit {
    var formattedTime: String {
        formatTime(time)
    }
    
    var formattedSplitTime: String {
        formatTime(splitTime)
    }
    
    var formattedPace: String {
        formatTime(pace)
    }
}

extension PersonalBest {
    var formattedTime: String {
        formatTime(time)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Helper Functions

private func formatTime(_ timeInterval: TimeInterval) -> String {
    let minutes = Int(timeInterval) / 60
    let seconds = Int(timeInterval) % 60
    let hundredths = Int((timeInterval.truncatingRemainder(dividingBy: 1)) * 100)
    
    if minutes > 0 {
        return String(format: "%d:%02d.%02d", minutes, seconds, hundredths)
    } else {
        return String(format: "%d.%02d", seconds, hundredths)
    }
}
