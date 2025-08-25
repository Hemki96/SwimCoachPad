import Foundation
import Combine
import AVFoundation
import UIKit

@MainActor
final class TrainingClockManager: ObservableObject {
    // MARK: - Published Properties
    @Published var currentSession: TrainingSession?
    @Published var trainingState: TrainingState = .idle
    @Published var currentPhase: TimerPhase = .work
    @Published var currentColor: TimerColor = .green
    @Published var timeRemaining: TimeInterval = 0
    @Published var totalElapsed: TimeInterval = 0
    @Published var currentGroupIndex: Int = 0
    @Published var currentSeriesIndex: Int = 0
    @Published var currentRepeatIndex: Int = 0
    @Published var events: [TimerEvent] = []
    @Published var config = TrainingConfig()
    @Published var needsSync = false
    @Published var isFullscreenMode = false
    
    // MARK: - Multi-Group Properties
    @Published var groupTimers: [GroupTimer] = []
    @Published var groupStates: [TrainingState] = []
    @Published var groupPhases: [TimerPhase] = []
    @Published var groupTimeRemaining: [TimeInterval] = []
    @Published var groupRepeatIndices: [Int] = []
    
    // MARK: - Private Properties
    private var timer: Timer?
    private var displayTimer: Timer?
    private var hapticsManager = HapticsAudioManager.shared
    private var cancellables = Set<AnyCancellable>()
    private var audioPlayer: AVAudioPlayer?
    private var lastSyncTime: Date?
    private var sessionStartTime: Date?
    private var intervalAdjustments: [IntervalAdjustment] = []
    
    // MARK: - Computed Properties
    var currentSeries: TrainingSeries? {
        guard let session = currentSession,
              currentSeriesIndex < session.series.count else { return nil }
        return session.series[currentSeriesIndex]
    }
    
    var currentGroup: TrainingGroup? {
        guard let session = currentSession,
              currentGroupIndex < session.groups.count else { return nil }
        return session.groups[currentGroupIndex]
    }
    
    var isMultiGroup: Bool {
        guard let session = currentSession else { return false }
        return session.groups.count > 1
    }
    
    var progress: Double {
        guard let series = currentSeries else { return 0 }
        let totalRepeats = series.repeats
        let completed = currentRepeatIndex
        return totalRepeats > 0 ? Double(completed) / Double(totalRepeats) : 0
    }
    
    // MARK: - Initialization
    init() {
        setupBindings()
        setupAudio()
    }
    
    private func setupBindings() {
        // Auto-save when session changes
        $currentSession
            .debounce(for: .seconds(2), scheduler: RunLoop.main)
            .sink { [weak self] session in
                if let session = session, self?.config.autoSave == true {
                    self?.saveSession(session)
                }
            }
            .store(in: &cancellables)
    }
    
    private func setupAudio() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            Logger.data.error("Failed to setup audio session: \(error)")
        }
    }
    
    // MARK: - Session Management
    func createSession(name: String, series: [TrainingSeries] = [], groups: [TrainingGroup] = []) {
        let session = TrainingSession(name: name, series: series, groups: groups)
        currentSession = session
        resetToInitialState()
        initializeGroupTimers()
    }
    
    func loadSession(_ session: TrainingSession) {
        currentSession = session
        resetToInitialState()
        initializeGroupTimers()
    }
    
    private func saveSession(_ session: TrainingSession) {
        Task {
            do {
                // Convert TrainingSession to Session and save
                let sessionRepo = SessionRepository()
                let domainSession = Session(
                    id: session.id,
                    date: session.startTime ?? Date(),
                    location: "Training Session",
                    poolLength: .short, // Default for now
                    notes: session.name
                )
                
                _ = try await sessionRepo.create(domainSession)
                Logger.data.info("Auto-saving session: \(session.name)")
            } catch {
                Logger.data.error("Failed to save session: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Fullscreen Mode
    func startFullscreenMode() {
        isFullscreenMode = true
        sessionStartTime = Date()
        startPreciseTimer()
        
        if config.alwaysOnDisplay {
            UIApplication.shared.isIdleTimerDisabled = true
        }
    }
    
    func stopFullscreenMode() {
        isFullscreenMode = false
        stopPreciseTimer()
        
        if config.alwaysOnDisplay {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }
    
    // MARK: - Precise Timer Implementation
    private func startPreciseTimer() {
        stopPreciseTimer()
        
        // Use high-precision timer for fullscreen mode
        if config.preciseTimer {
            timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    self?.updatePreciseTimer()
                }
            }
        } else {
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    self?.updateTimer()
                }
            }
        }
        
        // Start display timer for UI updates
        displayTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateDisplay()
            }
        }
    }
    
    private func stopPreciseTimer() {
        timer?.invalidate()
        timer = nil
        displayTimer?.invalidate()
        displayTimer = nil
    }
    
    private func updatePreciseTimer() {
        guard let _ = currentSession,
              let series = currentSeries else { return }
        
        let now = Date()
        let elapsed = now.timeIntervalSince(sessionStartTime ?? now)
        
        // Calculate current interval and repeat
        let intervalDuration = TimeInterval(series.intervalSec)
        let currentInterval = Int(elapsed / intervalDuration)
        let timeInCurrentInterval = elapsed.truncatingRemainder(dividingBy: intervalDuration)
        
        // Update repeat index
        currentRepeatIndex = min(currentInterval, series.repeats - 1)
        
        // Check if series is complete
        if currentInterval >= series.repeats {
            completeSeries()
            return
        }
        
        // Calculate time remaining to next start
        timeRemaining = intervalDuration - timeInCurrentInterval
        
        // Update phase based on time remaining
        updatePhase(for: timeRemaining)
        
        // Handle audio and haptic feedback
        handleFeedback(for: timeRemaining)
        
        // Update multi-group timers
        updateMultiGroupTimers()
    }
    
    private func updatePhase(for timeRemaining: TimeInterval) {
        let newPhase: TimerPhase
        
        if timeRemaining <= 3.0 && config.criticalWarning {
            newPhase = .critical
        } else if timeRemaining <= 5.0 && config.warningAt5s {
            newPhase = .warning
        } else if timeRemaining <= 3.0 && config.warningAt3s {
            newPhase = .warning
        } else {
            newPhase = .work
        }
        
        if newPhase != currentPhase {
            currentPhase = newPhase
            logPhaseChange(to: newPhase, at: timeRemaining)
        }
    }
    
    private func handleFeedback(for timeRemaining: TimeInterval) {
        let seconds = Int(timeRemaining)
        
        // Critical phase feedback (T-3s to 0s)
        if timeRemaining <= 3.0 && timeRemaining > 0 {
            if config.audioEnabled {
                playBeepSound()
            }
            if config.hapticEnabled {
                hapticsManager.lightHaptic()
            }
        }
        
        // Start signal (at 0s)
        if timeRemaining <= 0.1 && timeRemaining > -0.1 {
            if config.audioEnabled {
                playStartSignal()
            }
            if config.hapticEnabled {
                hapticsManager.heavyHaptic()
            }
        }
        
        // Warning phase feedback (T-5s to T-3s)
        if timeRemaining <= 5.0 && timeRemaining > 3.0 && seconds % 1 == 0 {
            if config.audioEnabled {
                playWarningSound()
            }
        }
    }
    
    // MARK: - Audio Feedback
    private func playBeepSound() {
        // Play short beep sound
        playSound(named: "beep_short")
    }
    
    private func playStartSignal() {
        // Play start signal
        playSound(named: "start_signal")
    }
    
    private func playWarningSound() {
        // Play warning sound
        playSound(named: "warning")
    }
    
    private func playSound(named soundName: String) {
        guard config.audioEnabled,
              let soundURL = Bundle.main.url(forResource: soundName, withExtension: "wav") else {
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.volume = Float(config.audioVolume)
            audioPlayer?.play()
        } catch {
            Logger.data.error("Failed to play sound \(soundName): \(error)")
        }
    }
    
    // MARK: - Multi-Group Support
    private func initializeGroupTimers() {
        guard let session = currentSession else { return }
        
        groupTimers = session.groups.enumerated().map { index, group in
            GroupTimer(
                groupIndex: index,
                series: session.series.first ?? TrainingSeries(label: "Default", repeats: 1, intervalSec: 60),
                startTime: Date()
            )
        }
        
        groupStates = Array(repeating: .idle, count: session.groups.count)
        groupPhases = Array(repeating: .work, count: session.groups.count)
        groupTimeRemaining = Array(repeating: 0, count: session.groups.count)
        groupRepeatIndices = Array(repeating: 0, count: session.groups.count)
    }
    
    private func updateMultiGroupTimers() {
        for (index, groupTimer) in groupTimers.enumerated() {
            let now = Date()
            let elapsed = now.timeIntervalSince(groupTimer.startTime)
            
            let intervalDuration = TimeInterval(groupTimer.series.intervalSec)
            let currentInterval = Int(elapsed / intervalDuration)
            let timeInCurrentInterval = elapsed.truncatingRemainder(dividingBy: intervalDuration)
            
            groupRepeatIndices[index] = min(currentInterval, groupTimer.series.repeats - 1)
            groupTimeRemaining[index] = intervalDuration - timeInCurrentInterval
            
            // Update phase for this group
            let newPhase = calculatePhase(for: groupTimeRemaining[index])
            if newPhase != groupPhases[index] {
                groupPhases[index] = newPhase
            }
        }
    }
    
    private func calculatePhase(for timeRemaining: TimeInterval) -> TimerPhase {
        if timeRemaining <= 3.0 && config.criticalWarning {
            return .critical
        } else if timeRemaining <= 5.0 && config.warningAt5s {
            return .warning
        } else if timeRemaining <= 3.0 && config.warningAt3s {
            return .warning
        } else {
            return .work
        }
    }
    
    // MARK: - Public Multi-Group Interface
    func switchGroup(_ groupIndex: Int) {
        guard groupIndex >= 0,
              let session = currentSession,
              groupIndex < session.groups.count else { return }
        
        currentGroupIndex = groupIndex
        
        // Log the group switch
        let event = TimerEvent(
            type: .phaseChange,
            timestamp: Date(),
            description: "Gruppe gewechselt zu \(session.groups[groupIndex].name)"
        )
        events.append(event)
    }
    
    func timeRemainingForGroup(_ groupIndex: Int) -> TimeInterval {
        guard groupIndex < groupTimeRemaining.count else { return 0 }
        return groupTimeRemaining[groupIndex]
    }
    
    func phaseForGroup(_ groupIndex: Int) -> TimerPhase {
        guard groupIndex < groupPhases.count else { return .work }
        return groupPhases[groupIndex]
    }
    
    func repeatIndexForGroup(_ groupIndex: Int) -> Int {
        guard groupIndex < groupRepeatIndices.count else { return 0 }
        return groupRepeatIndices[groupIndex]
    }
    
    func totalRepeatsForGroup(_ groupIndex: Int) -> Int {
        guard groupIndex < groupTimers.count else { return 0 }
        return groupTimers[groupIndex].series.repeats
    }
    
    // MARK: - On-the-fly Adjustments
    func adjustInterval(by adjustment: Int) {
        guard let series = currentSeries else { return }
        
        let adjustment = IntervalAdjustment(
            timestamp: Date(),
            oldInterval: series.intervalSec,
            newInterval: series.intervalSec + adjustment,
            repeatIndex: currentRepeatIndex
        )
        
        intervalAdjustments.append(adjustment)
        
        // Update the series interval
        if let session = currentSession {
            var updatedSession = session
            updatedSession.series[currentSeriesIndex].intervalSec += adjustment.newInterval - adjustment.oldInterval
            currentSession = updatedSession
            
            // Update group timers
            for (index, _) in groupTimers.enumerated() {
                groupTimers[index].series.intervalSec += adjustment.newInterval - adjustment.oldInterval
            }
        }
        
        // Log the adjustment
        logIntervalAdjustment(adjustment)
    }
    
    func skipRepeat() {
        guard let series = currentSeries else { return }
        
        if currentRepeatIndex < series.repeats - 1 {
            currentRepeatIndex += 1
            
            // Log the skip
            let event = TimerEvent(
                type: .skipRepeat,
                timestamp: Date(),
                description: "Wiederholung \(currentRepeatIndex) übersprungen"
            )
            events.append(event)
        }
    }
    
    // MARK: - Background/Foreground Handling
    func handleAppDidEnterBackground() {
        lastSyncTime = Date()
    }
    
    func handleAppWillEnterForeground() {
        guard let lastSync = lastSyncTime else { return }
        
        let timeInBackground = Date().timeIntervalSince(lastSync)
        
        // Adjust timers for time spent in background
        if let sessionStart = sessionStartTime {
            sessionStartTime = sessionStart.addingTimeInterval(timeInBackground)
        }
        
        // Update group timers
        for (index, _) in groupTimers.enumerated() {
            groupTimers[index].startTime = groupTimers[index].startTime.addingTimeInterval(timeInBackground)
        }
        
        needsSync = true
        
        // Hide sync indicator after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.needsSync = false
        }
    }
    
    // MARK: - Logging and Events
    private func logPhaseChange(to phase: TimerPhase, at timeRemaining: TimeInterval) {
        let event = TimerEvent(
            type: .phaseChange,
            timestamp: Date(),
            description: "Phase geändert zu \(phase.description) bei \(String(format: "%.1f", timeRemaining))s"
        )
        events.append(event)
    }
    
    private func logIntervalAdjustment(_ adjustment: IntervalAdjustment) {
        let event = TimerEvent(
            type: .intervalAdjustment,
            timestamp: Date(),
            description: "Intervall von \(adjustment.oldInterval)s auf \(adjustment.newInterval)s geändert"
        )
        events.append(event)
    }
    
    private func completeSeries() {
        trainingState = .completed
        
        let event = TimerEvent(
            type: .seriesComplete,
            timestamp: Date(),
            description: "Serie abgeschlossen"
        )
        events.append(event)
        
        // Play completion sound
        if config.audioEnabled {
            playSound(named: "series_complete")
        }
    }
    
    // MARK: - Legacy Timer Methods (for compatibility)
    private func updateTimer() {
        // Legacy timer update - used when precise timer is disabled
        guard trainingState == .running else { return }
        
        if timeRemaining > 0 {
            timeRemaining -= 0.1
        } else {
            handleIntervalComplete()
        }
    }
    
    private func updateDisplay() {
        // Update display at 60fps for smooth animations
        objectWillChange.send()
    }
    
    private func handleIntervalComplete() {
        guard let series = currentSeries else { return }
        
        if currentRepeatIndex < series.repeats - 1 {
            currentRepeatIndex += 1
            timeRemaining = TimeInterval(series.intervalSec)
        } else {
            completeSeries()
        }
    }
    
    // MARK: - Timer Control
    func start() {
        trainingState = .running
        sessionStartTime = Date()
        startPreciseTimer()
        
        // Start all group timers
        for (index, _) in groupTimers.enumerated() {
            groupTimers[index].startTime = Date()
            groupStates[index] = .running
        }
    }
    
    func pause() {
        trainingState = .paused
        stopPreciseTimer()
        
        // Pause all group timers
        for index in groupStates.indices {
            groupStates[index] = .paused
        }
    }
    
    func reset() {
        trainingState = .idle
        currentRepeatIndex = 0
        timeRemaining = 0
        currentPhase = .work
        stopPreciseTimer()
        
        // Reset all group timers
        for index in groupStates.indices {
            groupStates[index] = .idle
            groupRepeatIndices[index] = 0
            groupTimeRemaining[index] = 0
            groupPhases[index] = .work
        }
        
        // Reset session start time
        sessionStartTime = nil
    }
    
    private func resetToInitialState() {
        trainingState = .idle
        currentRepeatIndex = 0
        currentSeriesIndex = 0
        currentGroupIndex = 0
        timeRemaining = 0
        currentPhase = .work
        events.removeAll()
    }
}

// MARK: - Supporting Types

struct GroupTimer {
    let groupIndex: Int
    var series: TrainingSeries
    var startTime: Date
}

struct IntervalAdjustment {
    let timestamp: Date
    let oldInterval: Int
    let newInterval: Int
    let repeatIndex: Int
}

enum TimerEventType {
    case phaseChange
    case intervalAdjustment
    case skipRepeat
    case seriesComplete
}





















