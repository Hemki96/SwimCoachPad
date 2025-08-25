import SwiftUI
import AVFoundation

// MARK: - Fullscreen Training Clock View
struct FullscreenTrainingClockView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @Environment(\.dismiss) private var dismiss
    @State private var isScreenLocked = false
    @State private var showSettings = false
    @State private var orientationLock = UIDeviceOrientation.landscapeLeft
    @State private var audioPlayer: AVAudioPlayer?
    @State private var lastSyncTime: Date?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header with series info (minimal)
                    if let series = clockManager.currentSeries {
                        SeriesInfoHeader(series: series, clockManager: clockManager)
                            .frame(height: 60) // Fixed minimal height
                    }
                    
                    // Main timer display (maximized)
                    MainTimerDisplay(
                        clockManager: clockManager,
                        geometry: geometry
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    // Control buttons (minimal, only when not locked)
                    if !isScreenLocked {
                        ControlButtonsView(clockManager: clockManager)
                            .frame(height: 80) // Fixed minimal height
                    }
                    
                    // Lock indicator (minimal)
                    if isScreenLocked {
                        LockIndicatorView()
                            .frame(height: 40) // Fixed minimal height
                    }
                }
            }
        }
        .onAppear {
            setupAudio()
            lockOrientation()
            startFullscreenTimer()
        }
        .onDisappear {
            unlockOrientation()
            stopFullscreenTimer()
        }
        .gesture(
            // Tap to toggle lock when locked
            TapGesture()
                .onEnded { _ in
                    if isScreenLocked {
                        isScreenLocked = false
                    }
                }
        )
        .overlay(
            // Top buttons
            VStack {
                HStack {
                    // Close button
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.7))
                            .padding()
                    }
                    .accessibilityLabel("Schließen")
                    
                    Spacer()
                    
                    // Settings button
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.7))
                            .padding()
                    }
                    .accessibilityLabel("Einstellungen")
                }
                Spacer()
            }
        )
        .sheet(isPresented: $showSettings) {
            FullscreenSettingsView(
                clockManager: clockManager,
                isScreenLocked: $isScreenLocked
            )
        }
    }
    
    private func setupAudio() {
        // Setup audio session for background playback
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            Logger.data.error("Failed to setup audio session: \(error)")
        }
    }
    
    private func lockOrientation() {
        // Lock to landscape for better visibility using modern API
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscape))
        }
    }
    
    private func unlockOrientation() {
        // Allow all orientations when leaving fullscreen using modern API
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: .all))
        }
    }
    
    private func startFullscreenTimer() {
        // Start precise timer for fullscreen mode
        clockManager.startFullscreenMode()
    }
    
    private func stopFullscreenTimer() {
        // Stop fullscreen timer
        clockManager.stopFullscreenMode()
    }
}

// MARK: - Series Info Header
struct SeriesInfoHeader: View {
    let series: TrainingSeries
    @ObservedObject var clockManager: TrainingClockManager
    
    var body: some View {
        VStack(spacing: 8) {
            // Series description
            Text(seriesDescription)
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // Progress indicator
            HStack(spacing: 16) {
                // Repeat counter
                Text("\(clockManager.currentRepeatIndex + 1)/\(series.repeats)")
                    .font(.system(size: 28, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                
                // Progress bar
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .white))
                    .frame(width: 200)
            }
            
            // Target pace (if available)
            if let targetPace = series.targetPaceSec {
                Text("Ziel: \(targetPace)s/100m")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.black.opacity(0.3))
    }
    
    private var seriesDescription: String {
        let interval = series.intervalSec
        let minutes = interval / 60
        let seconds = interval % 60
        
        if minutes > 0 {
            return "\(series.repeats)×\(series.label) @ \(minutes):\(String(format: "%02d", seconds))"
        } else {
            return "\(series.repeats)×\(series.label) @ \(seconds)s"
        }
    }
    
    private var progress: Double {
        guard series.repeats > 0 else { return 0 }
        return Double(clockManager.currentRepeatIndex) / Double(series.repeats)
    }
}

// MARK: - Main Timer Display
struct MainTimerDisplay: View {
    @ObservedObject var clockManager: TrainingClockManager
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: 0) {
            // Main countdown timer (maximized)
            CountdownTimerView(
                timeRemaining: clockManager.timeRemaining,
                phase: clockManager.currentPhase,
                geometry: geometry
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Status indicator (minimal)
            StatusIndicatorView(clockManager: clockManager)
                .frame(height: 40) // Fixed minimal height
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Countdown Timer View
struct CountdownTimerView: View {
    let timeRemaining: TimeInterval
    let phase: TimerPhase
    let geometry: GeometryProxy
    
    @State private var pulseAnimation = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Minutes and seconds
            HStack(spacing: 0) {
                Text(minutesString)
                    .font(.system(size: timerFontSize, weight: .bold, design: .monospaced))
                    .foregroundColor(timerColor)
                    .minimumScaleFactor(0.5)
                
                Text(":")
                    .font(.system(size: timerFontSize, weight: .bold, design: .monospaced))
                    .foregroundColor(timerColor)
                    .minimumScaleFactor(0.5)
                
                Text(secondsString)
                    .font(.system(size: timerFontSize, weight: .bold, design: .monospaced))
                    .foregroundColor(timerColor)
                    .minimumScaleFactor(0.5)
            }
            .scaleEffect(pulseAnimation ? 1.05 : 1.0)
            .animation(
                .easeInOut(duration: 0.5)
                .repeatForever(autoreverses: true),
                value: pulseAnimation
            )
            
            // Hundredths (smaller)
            Text(hundredthsString)
                .font(.system(size: timerFontSize * 0.4, weight: .medium, design: .monospaced))
                .foregroundColor(timerColor.opacity(0.7))
                .minimumScaleFactor(0.5)
        }
        .onAppear {
            // Start pulse animation for warning phases
            if shouldPulse {
                pulseAnimation = true
            }
        }
        .onChange(of: shouldPulse) { _, newValue in
            pulseAnimation = newValue
        }
    }
    
    private var timerFontSize: CGFloat {
        // Maximize timer size - use 60% of screen height for the timer
        let availableHeight = geometry.size.height * 0.6
        let baseSize = availableHeight / 2.2 // Optimized ratio for font size
        return max(baseSize, 200) // Minimum size of 200pt for better visibility
    }
    
    private var minutesString: String {
        let minutes = Int(timeRemaining) / 60
        return String(format: "%02d", minutes)
    }
    
    private var secondsString: String {
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d", seconds)
    }
    
    private var hundredthsString: String {
        let hundredths = Int((timeRemaining.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d", hundredths)
    }
    
    private var timerColor: Color {
        switch phase {
        case .work:
            return .white
        case .warning:
            return .yellow
        case .critical:
            return .red
        case .rest:
            return .blue
        case .interval:
            return .purple
        }
    }
    
    private var shouldPulse: Bool {
        return phase == .warning || phase == .critical
    }
}

// MARK: - Status Indicator View
struct StatusIndicatorView: View {
    @ObservedObject var clockManager: TrainingClockManager
    
    var body: some View {
        VStack(spacing: 8) {
            // Phase indicator
            Text(phaseDescription)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(phaseColor)
            
            // Sync indicator
            if clockManager.needsSync {
                Text("Synchronisiert...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .transition(.opacity)
            }
        }
    }
    
    private var phaseDescription: String {
        switch clockManager.currentPhase {
        case .work:
            return "Arbeitsphase"
        case .warning:
            return "Vorwarnung"
        case .critical:
            return "Start!"
        case .rest:
            return "Pause"
        case .interval:
            return "Intervall"
        }
    }
    
    private var phaseColor: Color {
        switch clockManager.currentPhase {
        case .work:
            return .white
        case .warning:
            return .yellow
        case .critical:
            return .red
        case .rest:
            return .blue
        case .interval:
            return .purple
        }
    }
}

// MARK: - Control Buttons View
struct ControlButtonsView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @State private var showingAdjustmentAlert = false
    @State private var adjustmentValue: Int = 0
    
    var body: some View {
        VStack(spacing: 16) {
            // Main controls
            HStack(spacing: 20) {
                // Start/Pause
                Button(action: {
                    if clockManager.trainingState == .running {
                        clockManager.pause()
                    } else {
                        clockManager.start()
                    }
                }) {
                    Image(systemName: clockManager.trainingState == .running ? "pause.fill" : "play.fill")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(Color.blue)
                        .clipShape(Circle())
                }
                .accessibilityLabel(clockManager.trainingState == .running ? "Pause" : "Start")
                
                // Reset
                Button(action: {
                    clockManager.reset()
                }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(Color.red)
                        .clipShape(Circle())
                }
                .accessibilityLabel("Reset")
            }
            
            // Adjustment controls
            HStack(spacing: 20) {
                // -5 seconds
                Button(action: {
                    adjustmentValue = -5
                    showingAdjustmentAlert = true
                }) {
                    VStack {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 24))
                        Text("-5s")
                            .font(.caption)
                    }
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(Color.orange)
                    .clipShape(Circle())
                }
                .accessibilityLabel("Intervall um 5 Sekunden reduzieren")
                
                // Skip repeat
                Button(action: {
                    clockManager.skipRepeat()
                }) {
                    VStack {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 24))
                        Text("Überspringen")
                            .font(.caption)
                    }
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(Color.purple)
                    .clipShape(Circle())
                }
                .accessibilityLabel("Wiederholung überspringen")
                
                // +5 seconds
                Button(action: {
                    adjustmentValue = 5
                    showingAdjustmentAlert = true
                }) {
                    VStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                        Text("+5s")
                            .font(.caption)
                    }
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(Color.orange)
                    .clipShape(Circle())
                }
                .accessibilityLabel("Intervall um 5 Sekunden erhöhen")
            }
        }
        .padding(.bottom, 40)
        .alert("Intervall anpassen", isPresented: $showingAdjustmentAlert) {
            Button("Abbrechen", role: .cancel) { }
            Button("Anwenden") {
                clockManager.adjustInterval(by: adjustmentValue)
            }
        } message: {
            Text("Intervall wird ab der nächsten Wiederholung auf \(adjustmentValue > 0 ? "+" : "")\(adjustmentValue) Sekunden angepasst.")
        }
    }
}

// MARK: - Lock Indicator View
struct LockIndicatorView: View {
    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("Bildschirm gesperrt")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("Tippen zum Entsperren")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(40)
                .background(Color.black.opacity(0.8))
                .cornerRadius(20)
                Spacer()
            }
            Spacer()
        }
    }
}

// MARK: - Fullscreen Settings View
struct FullscreenSettingsView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @Binding var isScreenLocked: Bool
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Audio") {
                    Toggle("Audio aktiviert", isOn: $clockManager.config.audioEnabled)
                    Toggle("Haptisches Feedback", isOn: $clockManager.config.hapticEnabled)
                    
                    if clockManager.config.audioEnabled {
                        VStack(alignment: .leading) {
                            Text("Lautstärke")
                            Slider(value: $clockManager.config.audioVolume, in: 0...1)
                        }
                    }
                }
                
                Section("Warnungen") {
                    Toggle("Vorwarnung bei 5s", isOn: $clockManager.config.warningAt5s)
                    Toggle("Vorwarnung bei 3s", isOn: $clockManager.config.warningAt3s)
                    Toggle("Kritische Warnung", isOn: $clockManager.config.criticalWarning)
                }
                
                Section("Display") {
                    Toggle("Bildschirm sperren", isOn: $isScreenLocked)
                    Toggle("Always-On Display", isOn: $clockManager.config.alwaysOnDisplay)
                    Toggle("Orientierungssperre", isOn: $clockManager.config.orientationLock)
                }
                
                Section("Timer") {
                    Toggle("Auto-Save", isOn: $clockManager.config.autoSave)
                    Toggle("Präziser Timer", isOn: $clockManager.config.preciseTimer)
                }
            }
            .navigationTitle("Einstellungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Multi-Group Fullscreen View
struct MultiGroupFullscreenView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @State private var selectedGroupIndex = 0
    @State private var showAllGroups = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()
                
                if showAllGroups {
                    // Show all groups in grid
                    MultiGroupGridView(
                        clockManager: clockManager,
                        geometry: geometry
                    )
                } else {
                    // Show single group with navigation
                    VStack {
                        // Group selector
                        GroupSelectorView(
                            clockManager: clockManager,
                            selectedIndex: $selectedGroupIndex
                        )
                        
                        // Single group display
                        SingleGroupDisplayView(
                            clockManager: clockManager,
                            groupIndex: selectedGroupIndex,
                            geometry: geometry
                        )
                    }
                }
                
                // Toggle button
                VStack {
                    HStack {
                        Spacer()
                        Button(action: { showAllGroups.toggle() }) {
                            Image(systemName: showAllGroups ? "rectangle.grid.1x2" : "rectangle.grid.2x2")
                                .font(.title2)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                    }
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Multi-Group Grid View
struct MultiGroupGridView: View {
    @ObservedObject var clockManager: TrainingClockManager
    let geometry: GeometryProxy
    
    var body: some View {
        LazyVGrid(columns: gridColumns, spacing: 20) {
            ForEach(0..<(clockManager.currentSession?.groups.count ?? 0), id: \.self) { index in
                GroupTimerCard(
                    clockManager: clockManager,
                    groupIndex: index,
                    geometry: geometry
                )
            }
        }
        .padding(20)
    }
    
    private var gridColumns: [GridItem] {
        let groupCount = clockManager.currentSession?.groups.count ?? 1
        if groupCount <= 2 {
            return [GridItem(.flexible()), GridItem(.flexible())]
        } else {
            return [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        }
    }
}

// MARK: - Group Timer Card
struct GroupTimerCard: View {
    @ObservedObject var clockManager: TrainingClockManager
    let groupIndex: Int
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: 12) {
            // Group label
            Text("Gruppe \(groupLabel)")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(groupColor)
            
            // Timer display
            CountdownTimerView(
                timeRemaining: clockManager.timeRemainingForGroup(groupIndex),
                phase: clockManager.phaseForGroup(groupIndex),
                geometry: geometry
            )
            
            // Progress
            Text("\(clockManager.repeatIndexForGroup(groupIndex) + 1)/\(clockManager.totalRepeatsForGroup(groupIndex))")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white)
        }
        .padding(20)
        .background(Color.black.opacity(0.3))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(groupColor, lineWidth: 2)
        )
    }
    
    private var groupLabel: String {
        let labels = ["A", "B", "C", "D", "E", "F"]
        return groupIndex < labels.count ? labels[groupIndex] : "\(groupIndex + 1)"
    }
    
    private var groupColor: Color {
        let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange]
        return groupIndex < colors.count ? colors[groupIndex] : .white
    }
}

// MARK: - Group Selector View
struct GroupSelectorView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @Binding var selectedIndex: Int
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(0..<(clockManager.currentSession?.groups.count ?? 0), id: \.self) { index in
                    Button(action: { selectedIndex = index }) {
                        Text("Gruppe \(groupLabel(for: index))")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(selectedIndex == index ? .black : .white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(selectedIndex == index ? .white : .clear)
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(.white, lineWidth: 1)
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 10)
    }
    
    private func groupLabel(for index: Int) -> String {
        let labels = ["A", "B", "C", "D", "E", "F"]
        return index < labels.count ? labels[index] : "\(index + 1)"
    }
}

// MARK: - Single Group Display View
struct SingleGroupDisplayView: View {
    @ObservedObject var clockManager: TrainingClockManager
    let groupIndex: Int
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: 20) {
            // Group info
            Text("Gruppe \(groupLabel)")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(groupColor)
            
            // Timer display
            CountdownTimerView(
                timeRemaining: clockManager.timeRemainingForGroup(groupIndex),
                phase: clockManager.phaseForGroup(groupIndex),
                geometry: geometry
            )
            
            // Progress
            Text("\(clockManager.repeatIndexForGroup(groupIndex) + 1)/\(clockManager.totalRepeatsForGroup(groupIndex))")
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var groupLabel: String {
        let labels = ["A", "B", "C", "D", "E", "F"]
        return groupIndex < labels.count ? labels[groupIndex] : "\(groupIndex + 1)"
    }
    
    private var groupColor: Color {
        let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange]
        return groupIndex < colors.count ? colors[groupIndex] : .white
    }
}

#Preview {
    FullscreenTrainingClockView(clockManager: TrainingClockManager())
}
