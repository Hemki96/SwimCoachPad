import SwiftUI

struct BigClockView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @State private var pulseAnimation = false
    
    var body: some View {
        VStack(spacing: Constants.Design.sectionSpacing) {
            // Main Timer Display - MUCH BIGGER
            Card {
                VStack(spacing: Constants.Design.componentSpacing) {
                    // Phase Label
                    Text(phaseLabel)
                        .titleMedium()
                        .foregroundColor(.textSecondary)
                        .accessibilityLabel("Current phase: \(phaseLabel)")
                    
                    // BIG TIMER - Much larger display
                    VStack(spacing: 8) {
                        // Minutes and Seconds in large format
                        HStack(spacing: 0) {
                            Text("\(minutes)")
                                .font(.system(size: 80, weight: .bold, design: .monospaced))
                                .foregroundColor(timerColor)
                                .minimumScaleFactor(0.5)
                            
                            Text(":")
                                .font(.system(size: 80, weight: .bold, design: .monospaced))
                                .foregroundColor(timerColor)
                                .minimumScaleFactor(0.5)
                            
                            Text("\(seconds)")
                                .font(.system(size: 80, weight: .bold, design: .monospaced))
                                .foregroundColor(timerColor)
                                .minimumScaleFactor(0.5)
                        }
                        .scaleEffect(pulseAnimation ? 1.05 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.5)
                            .repeatForever(autoreverses: true),
                            value: pulseAnimation
                        )
                        
                        // Hundredths for precision
                        Text("\(hundredths)")
                            .font(.system(size: 30, weight: .medium, design: .monospaced))
                            .foregroundColor(timerColor.opacity(0.7))
                            .minimumScaleFactor(0.5)
                    }
                    .accessibilityLabel("Time remaining: \(clockManager.timeRemaining.formattedTime)")
                    .accessibilityValue("\(Int(clockManager.timeRemaining)) seconds")
                    
                    // Progress Indicator
                    if clockManager.currentSeries != nil {
                        ProgressView(value: clockManager.progress)
                            .progressViewStyle(LinearProgressViewStyle(tint: timerColor))
                            .frame(height: 12)
                            .accessibilityLabel("Progress: \(Int(clockManager.progress * 100))% complete")
                    }
                }
            }
            .withTimerAccessibility(
                timeElapsed: clockManager.totalElapsed,
                isRunning: clockManager.trainingState == .running
            )
            
            // Repeat Counter and Series Info
            HStack(spacing: Constants.Design.componentSpacing) {
                // Repeat Counter
                Card {
                    VStack(spacing: 8) {
                        Text("Wdh")
                            .caption()
                            .foregroundColor(.textSecondary)
                        
                        if let series = clockManager.currentSeries {
                            Text("\(clockManager.currentRepeatIndex + 1)/\(series.repeats)")
                                .titleLarge()
                                .foregroundColor(.textPrimary)
                                .accessibilityLabel("Repeat \(clockManager.currentRepeatIndex + 1) of \(series.repeats)")
                        } else {
                            Text("0/0")
                                .titleLarge()
                                .foregroundColor(.textSecondary)
                        }
                    }
                }
                .withRepeatCounterAccessibility(
                    current: clockManager.currentRepeatIndex + 1,
                    total: clockManager.currentSeries?.repeats ?? 0
                )
                
                // Series Info
                Card {
                    VStack(spacing: 8) {
                        Text("Series")
                            .caption()
                            .foregroundColor(.textSecondary)
                        
                        if let series = clockManager.currentSeries {
                            Text(series.label)
                                .titleSmall()
                                .foregroundColor(.textPrimary)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .accessibilityLabel("Current series: \(series.label)")
                        } else {
                            Text("No Series")
                                .titleSmall()
                                .foregroundColor(.textSecondary)
                        }
                    }
                }
                .withSeriesInfoAccessibility(
                    seriesName: clockManager.currentSeries?.label ?? "No Series"
                )
            }
            
            // Training State Indicator
            if clockManager.trainingState != .idle {
                Card {
                    HStack {
                        Circle()
                            .fill(stateColor)
                            .frame(width: 12, height: 12)
                            .accessibilityLabel("Training state: \(stateLabel)")
                        
                        Text(stateLabel)
                            .bodyMedium()
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                        if clockManager.trainingState == .running {
                            Text(formatElapsedTime())
                                .bodySmall()
                                .foregroundColor(.textSecondary)
                                .accessibilityLabel("Total elapsed time: \(formatElapsedTime())")
                        }
                    }
                }
                .withStateIndicatorAccessibility(
                    state: clockManager.trainingState,
                    elapsedTime: clockManager.totalElapsed
                )
            }
        }
        .onAppear {
            startPulseAnimation()
        }
        .onChange(of: clockManager.timeRemaining) { _, _ in
            updatePulseAnimation()
        }
    }
    
    // MARK: - Computed Properties
    
    private var minutes: String {
        let totalSeconds = Int(clockManager.timeRemaining)
        let mins = totalSeconds / 60
        return String(format: "%02d", mins)
    }
    
    private var seconds: String {
        let totalSeconds = Int(clockManager.timeRemaining)
        let secs = totalSeconds % 60
        return String(format: "%02d", secs)
    }
    
    private var hundredths: String {
        let totalSeconds = clockManager.timeRemaining
        let hundredths = Int((totalSeconds.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d", hundredths)
    }
    
    private var phaseLabel: String {
        switch clockManager.currentPhase {
        case .work:
            return "Work"
        case .rest:
            return "Rest"
        case .interval:
            return "Interval"
        case .warning:
            return "Warning"
        case .critical:
            return "Critical"
        }
    }
    
    private var timerColor: Color {
        switch clockManager.currentColor {
        case .green:
            return .success
        case .yellow:
            return .warning
        case .red:
            return .danger
        }
    }
    
    private var stateColor: Color {
        switch clockManager.trainingState {
        case .idle:
            return .neutral
        case .running:
            return .success
        case .paused:
            return .warning
        case .completed:
            return .danger
        }
    }
    
    private var stateLabel: String {
        switch clockManager.trainingState {
        case .idle:
            return "Ready"
        case .running:
            return "Running"
        case .paused:
            return "Paused"
        case .completed:
            return "Completed"
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatElapsedTime() -> String {
        let totalSeconds = Int(clockManager.totalElapsed)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
    
    private func startPulseAnimation() {
        // Start pulse animation when timer is running and time is low
        updatePulseAnimation()
    }
    
    private func updatePulseAnimation() {
        let shouldPulse = clockManager.trainingState == .running && 
                         clockManager.timeRemaining <= 10 && 
                         clockManager.timeRemaining > 0
        
        withAnimation(.easeInOut(duration: 0.3)) {
            pulseAnimation = shouldPulse
        }
    }
}

// MARK: - Accessibility Extensions

extension View {
    func withTimerAccessibility(timeElapsed: TimeInterval, isRunning: Bool) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("Training timer")
            .accessibilityValue("\(Int(timeElapsed)) seconds elapsed, \(isRunning ? "running" : "stopped")")
            .accessibilityHint("Double tap to start or stop the timer")
    }
    
    func withRepeatCounterAccessibility(current: Int, total: Int) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("Repeat counter")
            .accessibilityValue("\(current) of \(total) repeats completed")
    }
    
    func withSeriesInfoAccessibility(seriesName: String) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("Current series")
            .accessibilityValue(seriesName)
    }
    
    func withStateIndicatorAccessibility(state: TrainingState, elapsedTime: TimeInterval) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("Training status")
            .accessibilityValue("\(stateLabel(for: state)), \(Int(elapsedTime)) seconds elapsed")
    }
    
    private func stateLabel(for state: TrainingState) -> String {
        switch state {
        case .idle: return "Ready"
        case .running: return "Running"
        case .paused: return "Paused"
        case .completed: return "Completed"
        }
    }
}

#Preview {
    BigClockView(clockManager: {
        let manager = TrainingClockManager()
        manager.createSession(
            name: "Test Session",
            series: [
                TrainingSeries(
                    label: "Warm-up",
                    repeats: 4,
                    intervalSec: 60,
                    targetPaceSec: 55,
                    restSec: 30
                )
            ]
        )
        return manager
    }())
}
