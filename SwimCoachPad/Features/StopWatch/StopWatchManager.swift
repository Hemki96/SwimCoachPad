import Foundation
import Combine

@MainActor
final class StopWatchManager: ObservableObject {
    // MARK: - Published Properties
    @Published var currentSession: StopWatchSession?
    @Published var state = StopWatchState()
    @Published var config = StopWatchConfig()
    @Published var analytics: [AthleteAnalytics] = []
    @Published var heatmapData: [HeatmapData] = []
    
    // MARK: - Private Properties
    private var timer: Timer?
    private var hapticsManager = HapticsAudioManager.shared
    private var cancellables = Set<AnyCancellable>()
    private var undoTimer: Timer?
    
    // MARK: - Computed Properties
    var activeAthletes: [StopWatchAthlete] {
        return currentSession?.athletes.filter { $0.isActive } ?? []
    }
    
    var currentSeries: StopWatchSeries? {
        guard let session = currentSession,
              state.isRunning,
              session.currentSeriesIndex < session.series.count else { return nil }
        return session.series[session.currentSeriesIndex]
    }
    
    // MARK: - Initialization
    init() {
        setupBindings()
    }
    
    private func setupBindings() {
        // Auto-save when session changes
        $currentSession
            .debounce(for: .seconds(2), scheduler: RunLoop.main)
            .sink { [weak self] session in
                if let session = session {
                    self?.saveSession(session)
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Session Management
    func createSession(name: String, athletes: [StopWatchAthlete] = [], series: [StopWatchSeries] = []) {
        let session = StopWatchSession(name: name, athletes: athletes, series: series)
        currentSession = session
        resetState()
    }
    
    func loadSession(_ session: StopWatchSession) {
        currentSession = session
        resetState()
        calculateAnalytics()
        generateHeatmapData()
    }
    
    private func saveSession(_ session: StopWatchSession) {
        Task {
            do {
                // Convert StopWatchSession to Session and save
                let sessionRepo = SessionRepository()
                let domainSession = Session(
                    id: session.id,
                    date: session.startTime ?? Date(),
                    location: "StopWatch Session",
                    poolLength: .short, // Default for now
                    notes: session.name
                )
                
                _ = try await sessionRepo.create(domainSession)
                Logger.data.info("Auto-saving stopwatch session: \(session.name)")
            } catch {
                Logger.data.error("Failed to save stopwatch session: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Timer Control
    func start() {
        guard !state.isRunning else { return }
        
        state.isRunning = true
        state.startTime = Date()
        currentSession?.isActive = true
        currentSession?.startTime = Date()
        
        startTimer()
        
        if config.enableHapticFeedback {
            hapticsManager.lightHaptic()
        }
        if config.enableAudioFeedback {
            hapticsManager.playStartBeep()
        }
    }
    
    func stop() {
        guard state.isRunning else { return }
        
        state.isRunning = false
        currentSession?.isActive = false
        currentSession?.endTime = Date()
        
        stopTimer()
        
        if config.enableHapticFeedback {
            hapticsManager.heavyHaptic()
        }
    }
    
    func reset() {
        stop()
        resetState()
        calculateAnalytics()
        generateHeatmapData()
    }
    
    // MARK: - Athlete Actions
    func tapAthlete(_ athleteId: UUID) {
        guard state.isRunning else { return }
        
        // Stop the current split for this athlete
        stopSplit(for: athleteId)
        
        // Add to undo stack
        addToUndoStack(.stop)
        
        // Start undo timer
        startUndoTimer()
        
        if config.enableHapticFeedback {
            hapticsManager.mediumHaptic()
        }
    }
    
    func longPressAthlete(_ athleteId: UUID) {
        guard state.isRunning else { return }
        
        // Add split for this athlete
        addSplit(for: athleteId)
        
        // Add to undo stack
        addToUndoStack(.split)
        
        // Start undo timer
        startUndoTimer()
        
        if config.enableHapticFeedback {
            hapticsManager.heavyHaptic()
        }
    }
    
    // MARK: - Split Management
    private func stopSplit(for athleteId: UUID) {
        guard let session = currentSession,
              let athleteIndex = session.athletes.firstIndex(where: { $0.id == athleteId }),
              let currentSeries = currentSeries else { return }
        
        let splitTime = state.currentTime - state.lastSplitTime
        let totalTime = state.currentTime
        
        // Calculate pace
        let pace = calculatePace(splitTime: splitTime, distance: currentSeries.splitDistance)
        
        // Calculate delta to target
        let deltaToTarget = calculateDeltaToTarget(pace: pace, targetPace: session.athletes[athleteIndex].targetPace)
        
        // Check for negative split
        let isNegativeSplit = checkNegativeSplit(athleteId: athleteId, newPace: pace)
        
        // Create split
        let split = StopWatchSplit(
            seriesIndex: session.currentSeriesIndex,
            repeatIndex: session.athletes[athleteIndex].currentRepeatIndex,
            splitTime: splitTime,
            totalTime: totalTime,
            pace: pace,
            deltaToTarget: deltaToTarget,
            isNegativeSplit: isNegativeSplit
        )
        
        // Add split to athlete
        var updatedSession = session
        updatedSession.athletes[athleteIndex].splits.append(split)
        
        // Auto-assign to current repeat if enabled
        if config.autoAssignToCurrentRepeat {
            updatedSession.athletes[athleteIndex].currentRepeatIndex += 1
        }
        
        currentSession = updatedSession
        state.lastSplitTime = state.currentTime
        
        // Update analytics
        calculateAnalytics()
        generateHeatmapData()
    }
    
    private func addSplit(for athleteId: UUID) {
        // Similar to stopSplit but creates a split without stopping
        stopSplit(for: athleteId)
    }
    
    // MARK: - Undo Functionality
    func undoLastAction() {
        guard let lastAction = state.undoStack.last else { return }
        
        switch lastAction {
        case .stop:
            undoLastStop()
        case .split:
            undoLastSplit()
        default:
            break
        }
        
        // Remove from undo stack
        state.undoStack.removeLast()
        stopUndoTimer()
        
        if config.enableHapticFeedback {
            hapticsManager.lightHaptic()
        }
    }
    
    private func undoLastStop() {
        guard let session = currentSession else { return }
        
        var updatedSession = session
        
        // Find the last split and remove it
        for (athleteIndex, athlete) in updatedSession.athletes.enumerated() {
            if athlete.splits.last != nil {
                updatedSession.athletes[athleteIndex].splits.removeLast()
                
                // Decrement repeat index if auto-assign was used
                if config.autoAssignToCurrentRepeat && updatedSession.athletes[athleteIndex].currentRepeatIndex > 0 {
                    updatedSession.athletes[athleteIndex].currentRepeatIndex -= 1
                }
                
                break
            }
        }
        
        currentSession = updatedSession
        calculateAnalytics()
        generateHeatmapData()
    }
    
    private func undoLastSplit() {
        // Similar to undoLastStop
        undoLastStop()
    }
    
    private func addToUndoStack(_ action: StopWatchAction) {
        state.undoStack.append(action)
    }
    
    private func startUndoTimer() {
        stopUndoTimer()
        undoTimer = Timer.scheduledTimer(withTimeInterval: config.undoTimeout, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.clearUndoStack()
            }
        }
    }
    
    private func stopUndoTimer() {
        undoTimer?.invalidate()
        undoTimer = nil
    }
    
    private func clearUndoStack() {
        state.undoStack.removeAll()
    }
    
    // MARK: - Helper Methods
    private func calculatePace(splitTime: TimeInterval, distance: Int) -> Double {
        guard distance > 0 else { return 0 }
        return (splitTime / Double(distance)) * 100
    }
    
    private func calculateDeltaToTarget(pace: Double, targetPace: Int?) -> Double? {
        guard let targetPace = targetPace else { return nil }
        return pace - Double(targetPace)
    }
    
    private func checkNegativeSplit(athlete: StopWatchAthlete, newSplitTime: TimeInterval) -> Bool {
        guard athlete.splits.count >= 2 else { return false }
        
        let previousSplit = athlete.splits[athlete.splits.count - 2]
        return newSplitTime < previousSplit.splitTime
    }
    
    // MARK: - Timer Control
    func stopAthleteTimer(athleteId: UUID) {
        guard let session = currentSession,
              let athleteIndex = session.athletes.firstIndex(where: { $0.id == athleteId }) else { return }
        
        let currentTime = state.currentTime
        let splitTime = currentTime - state.lastSplitTime
        
        // Create new split
        let split = StopWatchSplit(
            seriesIndex: session.currentSeriesIndex,
            repeatIndex: session.athletes[athleteIndex].currentRepeatIndex,
            splitTime: splitTime,
            totalTime: currentTime,
            pace: calculatePace(splitTime: splitTime, distance: session.series[session.currentSeriesIndex].splitDistance.rawValue),
            deltaToTarget: calculateDeltaToTarget(pace: calculatePace(splitTime: splitTime, distance: session.series[session.currentSeriesIndex].splitDistance.rawValue), targetPace: session.athletes[athleteIndex].targetPace),
            timestamp: Date(),
            isNegativeSplit: checkNegativeSplit(athlete: session.athletes[athleteIndex], newSplitTime: splitTime),
            notes: nil
        )
        
        // Add split to athlete
        var updatedSession = session
        updatedSession.athletes[athleteIndex].splits.append(split)
        
        // Auto-increment repeat index if enabled
        if config.autoAssignToCurrentRepeat {
            updatedSession.athletes[athleteIndex].currentRepeatIndex += 1
        }
        
        currentSession = updatedSession
        state.lastSplitTime = currentTime
        
        // Add to undo stack
        addToUndoStack(.stop)
        startUndoTimer()
        
        // Update analytics
        calculateAnalytics()
        generateHeatmapData()
        
        if config.enableHapticFeedback {
            hapticsManager.mediumHaptic()
        }
    }
    
    // MARK: - Analytics
    func calculateAnalytics() {
        guard let session = currentSession else { return }
        
        var newAnalytics: [AthleteAnalytics] = []
        
        for athlete in session.athletes {
            let analytics = AthleteAnalytics(
                athleteId: athlete.id,
                seriesIndex: session.currentSeriesIndex,
                standardDeviation: athlete.standardDeviation,
                averagePace: athlete.averagePace,
                bestPace: athlete.bestPace,
                worstPace: athlete.worstPace,
                negativeSplitCount: athlete.negativeSplitCount,
                totalSplits: athlete.totalSplits,
                consistencyScore: athlete.consistencyScore
            )
            newAnalytics.append(analytics)
        }
        
        analytics = newAnalytics
    }
    
    func generateHeatmapData() {
        guard let session = currentSession else { return }
        
        var newHeatmapData: [HeatmapData] = []
        
        for athlete in session.athletes {
            for split in athlete.splits {
                let color = determineHeatmapColor(for: split.pace, targetPace: athlete.targetPace)
                let heatmapData = HeatmapData(
                    athleteId: athlete.id,
                    seriesIndex: split.seriesIndex,
                    repeatIndex: split.repeatIndex,
                    pace: split.pace,
                    color: color
                )
                newHeatmapData.append(heatmapData)
            }
        }
        
        heatmapData = newHeatmapData
    }
    
    // MARK: - Helper Methods
    private func calculatePace(splitTime: TimeInterval, distance: SplitDistance) -> Double {
        return splitTime * distance.paceMultiplier
    }
    
    private func checkNegativeSplit(athleteId: UUID, newPace: Double) -> Bool {
        guard let session = currentSession,
              let athlete = session.athletes.first(where: { $0.id == athleteId }),
              athlete.splits.count >= 2 else { return false }
        
        let previousPace = athlete.splits[athlete.splits.count - 2].pace
        return newPace < previousPace
    }
    
    private func determineHeatmapColor(for pace: Double, targetPace: Int?) -> HeatmapColor {
        guard let target = targetPace else {
            // No target pace, use absolute thresholds
            if pace < 60 { return .excellent }
            if pace < 90 { return .good }
            return .poor
        }
        
        let delta = abs(pace - Double(target))
        let percentage = (delta / Double(target)) * 100
        
        if percentage < 5 { return .excellent }
        if percentage < 15 { return .good }
        return .poor
    }
    
    private func resetState() {
        state = StopWatchState()
        analytics.removeAll()
        heatmapData.removeAll()
    }
    
    private func startTimer() {
        stopTimer()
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
        guard state.isRunning, let startTime = state.startTime else { return }
        state.currentTime = Date().timeIntervalSince(startTime)
    }
    
    // MARK: - Error Correction
    func enableErrorCorrectionMode() {
        state.errorCorrectionMode = true
    }
    
    func disableErrorCorrectionMode() {
        state.errorCorrectionMode = false
    }
    
    func editSplit(athleteId: UUID, splitIndex: Int, newSplitTime: TimeInterval) {
        guard let session = currentSession,
              let athleteIndex = session.athletes.firstIndex(where: { $0.id == athleteId }),
              splitIndex < session.athletes[athleteIndex].splits.count else { return }
        
        var updatedSession = session
        var updatedSplit = updatedSession.athletes[athleteIndex].splits[splitIndex]
        
        // Update split time and recalculate
        updatedSplit.splitTime = newSplitTime
        updatedSplit.pace = calculatePace(splitTime: newSplitTime, distance: currentSeries?.splitDistance ?? .fifty)
        updatedSplit.deltaToTarget = calculateDeltaToTarget(pace: updatedSplit.pace, targetPace: session.athletes[athleteIndex].targetPace)
        
        updatedSession.athletes[athleteIndex].splits[splitIndex] = updatedSplit
        currentSession = updatedSession
        
        calculateAnalytics()
        generateHeatmapData()
    }
    
    // MARK: - Series Management
    func nextSeries() {
        guard let session = currentSession,
              session.currentSeriesIndex < session.series.count - 1 else { return }
        
        var updatedSession = session
        updatedSession.currentSeriesIndex += 1
        
        // Reset repeat indices for all athletes
        for i in 0..<updatedSession.athletes.count {
            updatedSession.athletes[i].currentRepeatIndex = 0
        }
        
        currentSession = updatedSession
        state.lastSplitTime = 0
    }
    
    func previousSeries() {
        guard let session = currentSession,
              session.currentSeriesIndex > 0 else { return }
        
        var updatedSession = session
        updatedSession.currentSeriesIndex -= 1
        
        // Reset repeat indices for all athletes
        for i in 0..<updatedSession.athletes.count {
            updatedSession.athletes[i].currentRepeatIndex = 0
        }
        
        currentSession = updatedSession
        state.lastSplitTime = 0
    }
}
