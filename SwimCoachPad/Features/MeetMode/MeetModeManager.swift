import Foundation
import Combine
import UIKit

@MainActor
class MeetModeManager: ObservableObject {
    // MARK: - Published Properties
    @Published var state = MeetModeState()
    @Published var config = MeetModeConfig()
    @Published var meets: [MeetModeMeet] = []
    @Published var athletes: [MeetAthlete] = []
    @Published var results: [MeetResult] = []
    
    // MARK: - Private Properties
    private var timer: Timer?
    private var hapticsManager = HapticsAudioManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    var formattedCurrentTime: String {
        formatTime(state.currentTime)
    }
    
    var isReadyToStart: Bool {
        state.currentHeat != nil && 
        state.currentHeat!.activeLanes.count > 0 &&
        !state.isTiming
    }
    
    var canAddSplit: Bool {
        state.isTiming && state.selectedLaneId != nil
    }
    
    var selectedLane: MeetLane? {
        guard let selectedLaneId = state.selectedLaneId,
              let currentHeat = state.currentHeat else { return nil }
        return currentHeat.lanes.first { $0.id == selectedLaneId }
    }
    
    var activeLanes: [MeetLane] {
        guard let currentHeat = state.currentHeat else { return [] }
        return currentHeat.lanes.filter { $0.isActive }
    }
    
    // MARK: - Initialization
    init() {
        setupBindings()
        loadData()
    }
    
    // MARK: - Setup Methods
    private func setupBindings() {
        // Auto-save configuration changes
        $config
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.saveConfig()
            }
            .store(in: &cancellables)
    }
    
    private func loadData() {
        loadMeets()
        loadAthletes()
        loadConfig()
    }
    
    // MARK: - Meet Management
    func createMeet(name: String, date: Date, location: String?, poolLength: PoolLength) {
        let meet = MeetModeMeet(name: name, date: date, location: location, poolLength: poolLength)
        meets.append(meet)
        saveMeets()
    }
    
    func selectMeet(_ meet: MeetModeMeet) {
        state.currentMeet = meet
        state.currentEvent = nil
        state.currentHeat = nil
        state.showResults = false
    }
    
    func createEvent(name: String, distance: Int, stroke: Stroke, order: Int) {
        guard var currentMeet = state.currentMeet else { return }
        
        let event = MeetEvent(name: name, distance: distance, stroke: stroke, order: order)
        currentMeet.events.append(event)
        
        if let meetIndex = meets.firstIndex(where: { $0.id == currentMeet.id }) {
            meets[meetIndex] = currentMeet
            state.currentMeet = currentMeet
        }
        
        saveMeets()
    }
    
    func selectEvent(_ event: MeetEvent) {
        state.currentEvent = event
        state.currentHeat = nil
        state.showResults = false
    }
    
    func createHeat(number: Int, lanes: [MeetLane]) {
        guard var currentEvent = state.currentEvent,
              var currentMeet = state.currentMeet else { return }
        
        let heat = MeetHeat(number: number, lanes: lanes)
        currentEvent.heats.append(heat)
        
        if let eventIndex = currentMeet.events.firstIndex(where: { $0.id == currentEvent.id }) {
            currentMeet.events[eventIndex] = currentEvent
            state.currentEvent = currentEvent
        }
        
        if let meetIndex = meets.firstIndex(where: { $0.id == currentMeet.id }) {
            meets[meetIndex] = currentMeet
            state.currentMeet = currentMeet
        }
        
        saveMeets()
    }
    
    func selectHeat(_ heat: MeetHeat) {
        state.currentHeat = heat
        state.activeLanes = heat.activeLanes
        state.splitDistances = calculateSplitDistances()
        state.showResults = false
    }
    
    // MARK: - Athlete Management
    func addAthlete(name: String, code: String, year: Int?) {
        let athlete = MeetAthlete(name: name, code: code, year: year)
        athletes.append(athlete)
        saveAthletes()
    }
    
    func assignAthleteToLane(_ athlete: MeetAthlete, laneNumber: Int) {
        guard var currentHeat = state.currentHeat,
              var currentEvent = state.currentEvent,
              var currentMeet = state.currentMeet else { return }
        
        if let laneIndex = currentHeat.lanes.firstIndex(where: { $0.number == laneNumber }) {
            currentHeat.lanes[laneIndex].athlete = athlete
            state.currentHeat = currentHeat
        }
        
        // Update the event and meet
        if let heatIndex = currentEvent.heats.firstIndex(where: { $0.id == currentHeat.id }) {
            currentEvent.heats[heatIndex] = currentHeat
            state.currentEvent = currentEvent
        }
        
        if let eventIndex = currentMeet.events.firstIndex(where: { $0.id == currentEvent.id }) {
            currentMeet.events[eventIndex] = currentEvent
            state.currentMeet = currentMeet
        }
        
        if let meetIndex = meets.firstIndex(where: { $0.id == currentMeet.id }) {
            meets[meetIndex] = currentMeet
        }
        
        saveMeets()
    }
    
    // MARK: - Timing Methods
    func startTiming() {
        guard isReadyToStart else { return }
        
        state.isTiming = true
        state.startTime = Date()
        state.currentTime = 0
        
        // Initialize results for all active lanes
        if var currentHeat = state.currentHeat {
            for i in 0..<currentHeat.lanes.count {
                if currentHeat.lanes[i].athlete != nil {
                    currentHeat.lanes[i].result = MeetResult(status: .inProgress)
                }
            }
            state.currentHeat = currentHeat
        }
        
        startTimer()
        playStartSound()
        triggerHapticFeedback(.medium)
    }
    
    func stopTiming() {
        state.isTiming = false
        stopTimer()
        
        // Finalize all active results
        if var currentHeat = state.currentHeat {
            for i in 0..<currentHeat.lanes.count {
                if var result = currentHeat.lanes[i].result,
                   result.status == .inProgress {
                    result.endTime = Date()
                    result.totalTime = state.currentTime
                    result.status = .finished
                    currentHeat.lanes[i].result = result
                }
            }
            state.currentHeat = currentHeat
            saveResults()
        }
        
        triggerHapticFeedback(.heavy)
    }
    
    func startRace() {
        guard let currentHeat = state.currentHeat else { return }
        
        state.isTiming = true
        state.raceStartTime = Date()
        state.currentTime = 0
        
        // Initialize results for all active lanes
        for i in 0..<currentHeat.lanes.count {
            if currentHeat.lanes[i].isActive {
                state.currentHeat?.lanes[i].result = MeetResult(
                    startTime: Date(),
                    splits: [],
                    status: .inProgress
                )
            }
        }
        
        startTimer()
        triggerHapticFeedback(.heavy)
        playAudio(.start)
    }
    
    func finishRace() {
        guard let currentHeat = state.currentHeat else { return }
        
        state.isTiming = false
        state.raceEndTime = Date()
        
        // Finalize results for all active lanes
        for i in 0..<currentHeat.lanes.count {
            if var result = state.currentHeat?.lanes[i].result,
               result.status == .inProgress {
                result.status = .finished
                result.endTime = Date()
                result.totalTime = state.currentTime
                state.currentHeat?.lanes[i].result = result
            }
        }
        
        stopTimer()
        triggerHapticFeedback(.heavy)
        playAudio(.finish)
        saveResults()
    }
    
    func addSplit(for laneId: UUID, distance: Int) {
        guard let laneIndex = state.currentHeat?.lanes.firstIndex(where: { $0.id == laneId }),
              var result = state.currentHeat?.lanes[laneIndex].result,
              result.status == .inProgress else { return }
        
        let splitTime = state.currentTime
        let previousSplit = result.splits.last
        let splitDuration = previousSplit != nil ? splitTime - previousSplit!.time : splitTime
        let pace = (splitDuration / Double(distance - (previousSplit?.distance ?? 0))) * 100
        
        let split = MeetSplit(
            distance: distance,
            time: splitTime,
            splitTime: splitDuration,
            pace: pace
        )
        
        result.splits.append(split)
        
        if var currentHeat = state.currentHeat {
            currentHeat.lanes[laneIndex].result = result
            state.currentHeat = currentHeat
        }
        
        triggerHapticFeedback(.light)
    }
    
    func addManualSplit(laneId: UUID, distance: Int, time: TimeInterval, notes: String?) {
        guard let laneIndex = state.currentHeat?.lanes.firstIndex(where: { $0.id == laneId }),
              var result = state.currentHeat?.lanes[laneIndex].result else { return }
        
        let previousSplit = result.splits.last
        let splitDuration = previousSplit != nil ? time - previousSplit!.time : time
        let pace = (splitDuration / Double(distance - (previousSplit?.distance ?? 0))) * 100
        
        let split = MeetSplit(
            distance: distance,
            time: time,
            splitTime: splitDuration,
            pace: pace,
            notes: notes
        )
        
        result.splits.append(split)
        
        if var currentHeat = state.currentHeat {
            currentHeat.lanes[laneIndex].result = result
            state.currentHeat = currentHeat
        }
        
        triggerHapticFeedback(.light)
    }
    
    func selectLane(_ laneId: UUID) {
        state.selectedLaneId = laneId
    }
    
    // MARK: - Results Management
    func showResults() {
        state.showResults = true
    }
    
    func hideResults() {
        state.showResults = false
    }
    
    func disqualifyLane(_ laneId: UUID) {
        guard let laneIndex = state.currentHeat?.lanes.firstIndex(where: { $0.id == laneId }),
              var result = state.currentHeat?.lanes[laneIndex].result else { return }
        
        result.status = .disqualified
        result.endTime = Date()
        
        if var currentHeat = state.currentHeat {
            currentHeat.lanes[laneIndex].result = result
            state.currentHeat = currentHeat
            saveResults()
        }
    }
    
    func checkPersonalBest(for result: MeetResult, athlete: MeetAthlete, event: MeetEvent) -> Bool {
        guard let totalTime = result.totalTime else { return false }
        
        let existingPB = athlete.personalBests.first { pb in
            pb.distance == event.distance && pb.stroke == event.stroke
        }
        
        if let existingPB = existingPB {
            return totalTime < existingPB.time
        } else {
            // First time for this distance/stroke combination
            return true
        }
    }
    
    func updatePersonalBest(for result: MeetResult, athlete: MeetAthlete, event: MeetEvent) {
        guard let totalTime = result.totalTime else { return }
        
        let newPB = PersonalBest(
            distance: event.distance,
            stroke: event.stroke,
            time: totalTime,
            date: Date(),
            meetName: state.currentMeet?.name
        )
        
        if let athleteIndex = athletes.firstIndex(where: { $0.id == athlete.id }) {
            // Remove old PB if exists
            athletes[athleteIndex].personalBests.removeAll { pb in
                pb.distance == event.distance && pb.stroke == event.stroke
            }
            
            // Add new PB
            athletes[athleteIndex].personalBests.append(newPB)
            saveAthletes()
        }
    }
    
    // MARK: - Analytics
    func calculateAnalytics(for athlete: MeetAthlete) -> [String: Any] {
        let results = getAllResults(for: athlete)
        
        var analytics: [String: Any] = [:]
        
        // Average times by distance
        var averageTimes: [Int: Double] = [:]
        var bestTimes: [Int: Double] = [:]
        
        for result in results {
            guard let totalTime = result.totalTime else { continue }
            
            // This would need to be enhanced to get the event distance
            // For now, we'll use a placeholder
            let distance = 100 // This should come from the event
            
            if averageTimes[distance] == nil {
                averageTimes[distance] = 0
                bestTimes[distance] = totalTime
            }
            
            averageTimes[distance]! += totalTime
            bestTimes[distance] = min(bestTimes[distance]!, totalTime)
        }
        
        // Calculate averages
        for (distance, totalTime) in averageTimes {
            let count = Double(results.filter({ $0.totalTime != nil }).count)
            if count > 0 {
                averageTimes[distance] = totalTime / count
            }
        }
        
        analytics["averageTimes"] = averageTimes
        analytics["bestTimes"] = bestTimes
        analytics["totalRaces"] = results.count
        
        return analytics
    }
    
    // MARK: - Private Methods
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateTimer()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateTimer() {
        guard state.isTiming,
              let startTime = state.raceStartTime else { return }
        
        state.currentTime = Date().timeIntervalSince(startTime)
    }
    
    private func calculateSplitDistances() -> [Int] {
        guard let event = state.currentEvent else { return config.splitDistances }
        
        let distance = event.distance
        var splits: [Int] = []
        
        // Calculate appropriate splits based on distance
        if distance <= 100 {
            splits = [25, 50, 100]
        } else if distance <= 200 {
            splits = [50, 100, 150, 200]
        } else if distance <= 400 {
            splits = [100, 200, 300, 400]
        } else if distance <= 800 {
            splits = [200, 400, 600, 800]
        } else {
            splits = [400, 800, 1200, 1500]
        }
        
        return splits.filter { $0 <= distance }
    }
    
    private func getAllResults(for athlete: MeetAthlete) -> [MeetResult] {
        return meets.flatMap { meet in
            meet.events.flatMap { event in
                event.heats.flatMap { heat in
                    heat.lanes.compactMap { lane in
                        if lane.athlete?.id == athlete.id {
                            return lane.result
                        }
                        return nil
                    }
                }
            }
        }
    }
    

    
    private func playStartSound() {
        if config.enableAudioFeedback {
            hapticsManager.playStartBeep()
        }
    }
    
    private func triggerHapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        if config.enableHapticFeedback {
            switch style {
            case .light:
                hapticsManager.lightHaptic()
            case .medium:
                hapticsManager.mediumHaptic()
            case .heavy:
                hapticsManager.heavyHaptic()
            case .soft:
                hapticsManager.lightHaptic()
            case .rigid:
                hapticsManager.heavyHaptic()
            @unknown default:
                hapticsManager.mediumHaptic()
            }
        }
    }
    
    private func playAudio(_ type: AudioType) {
        if config.enableAudioFeedback {
            switch type {
            case .start:
                hapticsManager.playStartBeep()
            case .finish:
                hapticsManager.playFinishBeep()
            case .split:
                hapticsManager.playSplitBeep()
            }
        }
    }
    
    private enum AudioType {
        case start, finish, split
    }
    
    // MARK: - Persistence
    private func saveMeets() {
        // Implementation for saving meets to persistent storage
    }
    
    private func loadMeets() {
        // Implementation for loading meets from persistent storage
    }
    
    private func saveAthletes() {
        // Implementation for saving athletes to persistent storage
    }
    
    private func loadAthletes() {
        // Implementation for loading athletes from persistent storage
    }
    
    private func saveResults() {
        // Implementation for saving results to persistent storage
    }
    
    private func saveConfig() {
        // Implementation for saving configuration to persistent storage
    }
    
    private func loadConfig() {
        // Implementation for loading configuration from persistent storage
    }
    
    // MARK: - Helper Methods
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
}
