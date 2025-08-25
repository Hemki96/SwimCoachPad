import SwiftUI

// MARK: - Accessibility Extensions
extension View {
    // MARK: - Timer Accessibility
    func timerAccessibility(
        timeElapsed: TimeInterval,
        isRunning: Bool,
        currentRep: Int? = nil,
        totalReps: Int? = nil
    ) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel(timerAccessibilityLabel(
                timeElapsed: timeElapsed,
                isRunning: isRunning,
                currentRep: currentRep,
                totalReps: totalReps
            ))
            .accessibilityValue(timerAccessibilityValue(timeElapsed: timeElapsed))
            .accessibilityHint(timerAccessibilityHint(isRunning: isRunning))
    }
    
    // MARK: - Rest Timer Accessibility
    func restTimerAccessibility(
        restTimeRemaining: TimeInterval,
        isResting: Bool
    ) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("Rest timer")
            .accessibilityValue(restTimerAccessibilityValue(restTimeRemaining: restTimeRemaining))
            .accessibilityHint(restTimerAccessibilityHint(isResting: isResting))
    }
    
    // MARK: - Repetition Index Accessibility
    func repetitionAccessibility(
        currentRep: Int,
        totalReps: Int
    ) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("Repetition progress")
            .accessibilityValue("\(currentRep) of \(totalReps) repetitions")
            .accessibilityHint("Shows current repetition number")
    }
    
    // MARK: - Start/Stop Button Accessibility
    func startStopAccessibility(isRunning: Bool) -> some View {
        self.accessibilityLabel(isRunning ? "Stop timer" : "Start timer")
            .accessibilityHint(isRunning ? "Double tap to stop the timer" : "Double tap to start the timer")
            .accessibilityValue(isRunning ? "Timer is running" : "Timer is stopped")
    }
    
    // MARK: - Reset Button Accessibility
    func resetAccessibility() -> some View {
        self.accessibilityLabel("Reset timer")
            .accessibilityHint("Double tap to reset the timer to zero")
    }
    
    // MARK: - Settings Accessibility
    func settingsAccessibility() -> some View {
        self.accessibilityLabel("Settings")
            .accessibilityHint("Double tap to open timer settings")
    }
    
    // MARK: - Dynamic Type Support
    func dynamicTypeSupport() -> some View {
        self.dynamicTypeSize(.xSmall ... .accessibility3)
    }
    
    // MARK: - Minimum Hit Target
    func minimumHitTarget() -> some View {
        self.frame(minWidth: 48, minHeight: 48)
    }
    
    // MARK: - High Contrast Support
    func highContrastSupport() -> some View {
        self.accessibilityShowsLargeContentViewer()
    }
}

// MARK: - Accessibility Helper Functions
private func timerAccessibilityLabel(
    timeElapsed: TimeInterval,
    isRunning: Bool,
    currentRep: Int?,
    totalReps: Int?
) -> String {
    var label = "Timer"
    
    if let currentRep = currentRep, let totalReps = totalReps {
        label += ", repetition \(currentRep) of \(totalReps)"
    }
    
    label += isRunning ? ", running" : ", stopped"
    
    return label
}

private func timerAccessibilityValue(timeElapsed: TimeInterval) -> String {
    let minutes = Int(timeElapsed) / 60
    let seconds = Int(timeElapsed) % 60
    return String(format: "%d minutes and %d seconds", minutes, seconds)
}

private func timerAccessibilityHint(isRunning: Bool) -> String {
    return isRunning ? "Timer is currently running" : "Timer is currently stopped"
}

private func restTimerAccessibilityValue(restTimeRemaining: TimeInterval) -> String {
    let minutes = Int(restTimeRemaining) / 60
    let seconds = Int(restTimeRemaining) % 60
    
    if minutes > 0 {
        return String(format: "%d minutes and %d seconds remaining", minutes, seconds)
    } else {
        return String(format: "%d seconds remaining", seconds)
    }
}

private func restTimerAccessibilityHint(isResting: Bool) -> String {
    return isResting ? "Rest period is active" : "Rest period is not active"
}

// MARK: - Accessibility Modifiers for Specific Components
extension PrimaryButton {
    func enhancedAccessibility() -> some View {
        self
            .minimumHitTarget()
            .dynamicTypeSupport()
            .highContrastSupport()
    }
}

extension SwimToggle {
    func enhancedAccessibility() -> some View {
        self
            .minimumHitTarget()
            .dynamicTypeSupport()
    }
}

extension Tag {
    func enhancedAccessibility() -> some View {
        self
            .minimumHitTarget()
            .dynamicTypeSupport()
    }
}

extension Card {
    func enhancedAccessibility() -> some View {
        self
            .dynamicTypeSupport()
    }
}

extension SwimGauge {
    func enhancedAccessibility() -> some View {
        self
            .dynamicTypeSupport()
            .highContrastSupport()
    }
}

// MARK: - VoiceOver Announcements
class AccessibilityAnnouncer: ObservableObject {
    static let shared = AccessibilityAnnouncer()
    
    private init() {}
    
    func announce(_ message: String) {
        UIAccessibility.post(notification: .announcement, argument: message)
    }
    
    func announceTimerStart() {
        announce("Timer started")
    }
    
    func announceTimerStop() {
        announce("Timer stopped")
    }
    
    func announceTimerReset() {
        announce("Timer reset")
    }
    
    func announceRepetitionComplete(currentRep: Int, totalReps: Int) {
        announce("Repetition \(currentRep) of \(totalReps) complete")
    }
    
    func announceRestPeriodStart() {
        announce("Rest period started")
    }
    
    func announceRestPeriodEnd() {
        announce("Rest period ended")
    }
    
    func announceGoalAchieved() {
        announce("Goal achieved")
    }
    
    func announceWarning(_ message: String) {
        announce("Warning: \(message)")
    }
    
    func announceError(_ message: String) {
        announce("Error: \(message)")
    }
}

// MARK: - Accessibility Constants
struct AccessibilityConstants {
    static let minimumHitTargetSize: CGFloat = 48
    static let recommendedHitTargetSize: CGFloat = 60
    
    static let voiceOverDelay: TimeInterval = 0.5
    static let announcementDelay: TimeInterval = 1.0
    
    // Accessibility labels
    static let timerLabel = "Timer"
    static let restTimerLabel = "Rest Timer"
    static let startButtonLabel = "Start Timer"
    static let stopButtonLabel = "Stop Timer"
    static let resetButtonLabel = "Reset Timer"
    static let settingsButtonLabel = "Settings"
    
    // Accessibility hints
    static let startTimerHint = "Double tap to start the timer"
    static let stopTimerHint = "Double tap to stop the timer"
    static let resetTimerHint = "Double tap to reset the timer"
    static let settingsHint = "Double tap to open settings"
}
