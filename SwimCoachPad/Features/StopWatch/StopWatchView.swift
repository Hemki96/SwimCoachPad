import SwiftUI

struct StopWatchView: View {
    @StateObject private var stopWatchManager = StopWatchManager()
    @State private var showingSessionEditor = false
    @State private var showingSettings = false
    @State private var showingAnalytics = false
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header (minimal)
                headerView
                    .frame(height: 80) // Fixed minimal height
                
                // Main Content (maximized)
                if stopWatchManager.currentSession != nil {
                    mainContentView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    noSessionView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle()) // Force full screen on iPad
        .sheet(isPresented: $showingSessionEditor) {
            StopWatchSessionEditorView(stopWatchManager: stopWatchManager)
        }
        .sheet(isPresented: $showingSettings) {
            StopWatchSettingsView(config: $stopWatchManager.config)
        }
        .sheet(isPresented: $showingAnalytics) {
            AnalyticsView(stopWatchManager: stopWatchManager)
        }
    }
    
    private var headerView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Title and Controls
            HStack {
                Text("StopWatch")
                    .titleLarge()
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                HStack(spacing: Constants.Design.componentSpacing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gearshape")
                            .font(.title2)
                            .foregroundColor(.interactivePrimary)
                    }
                    .minimumHitTarget()
                    
                    Button(action: { showingAnalytics = true }) {
                        Image(systemName: "chart.bar")
                            .font(.title2)
                            .foregroundColor(.interactivePrimary)
                    }
                    .minimumHitTarget()
                }
            }
            
            // Session Info
            if let session = stopWatchManager.currentSession {
                HStack {
                                            Text(session.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                    
                    Spacer()
                    
                                            Text("\(session.athletes.count) Athleten")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    
                    Button("Bearbeiten") {
                        showingSessionEditor = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding(Constants.Design.padding)
        .background(Color.backgroundPrimary)
    }
    
    private var mainContentView: some View {
        VStack(spacing: 0) {
            // Tab Selection (minimal)
            Picker("View", selection: $selectedTab) {
                Text("Athletes").tag(0)
                Text("Timer").tag(1)
                Text("Splits").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, Constants.Design.padding)
            .padding(.vertical, 8)
            .frame(height: 50) // Fixed minimal height
            
            // Tab Content (maximized)
            TabView(selection: $selectedTab) {
                athletesTab
                    .tag(0)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                timerTab
                    .tag(1)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                splitsTab
                    .tag(2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private var athletesTab: some View {
        ScrollView {
            VStack(spacing: Constants.Design.componentSpacing) {
                // Athletes Grid
                AthletesGrid(stopWatchManager: stopWatchManager)
                
                // Quick Actions
                if stopWatchManager.state.isRunning {
                    quickActionsView
                }
            }
            .padding(Constants.Design.padding)
        }
    }
    
    private var timerTab: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Large Timer Display
            VStack(spacing: 16) {
                Text(stopWatchManager.state.currentTime.formattedTime)
                    .largeDisplayTimer()
                    .foregroundColor(.textPrimary)
                    .monospacedDigit()
                
                if let selectedAthleteId = stopWatchManager.state.selectedAthleteId,
                   let selectedAthlete = stopWatchManager.currentSession?.athletes.first(where: { $0.id == selectedAthleteId }) {
                    VStack(spacing: 8) {
                        Text("Selected: \(selectedAthlete.code)")
                            .titleMedium()
                            .foregroundColor(.interactivePrimary)
                        
                        if let lastSplit = selectedAthlete.currentSplit {
                            Text("Last: \(lastSplit.formattedSplitTime)")
                                .titleSmall()
                                .foregroundColor(.textSecondary)
                        }
                    }
                }
            }
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(Color.backgroundSecondary)
            )
            .padding(Constants.Design.padding)
            
            // Timer Controls
            timerControlsView
            
            Spacer()
        }
    }
    
    private var splitsTab: some View {
        ScrollView {
            VStack(spacing: Constants.Design.componentSpacing) {
                ForEach(stopWatchManager.currentSession?.athletes ?? [], id: \.id) { athlete in
                    AthleteSplitsCard(athlete: athlete)
                }
            }
            .padding(Constants.Design.padding)
        }
    }
    
    private var quickActionsView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            Text("Quick Actions")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            HStack(spacing: Constants.Design.componentSpacing) {
                Button("Undo Last") {
                    stopWatchManager.undoLastAction()
                }
                .buttonStyle(.bordered)
                .disabled(stopWatchManager.state.undoStack.isEmpty)
                
                Button("Add Split") {
                    if let selectedId = stopWatchManager.state.selectedAthleteId {
                        stopWatchManager.longPressAthlete(selectedId)
                    }
                }
                .buttonStyle(.bordered)
                .disabled(stopWatchManager.state.selectedAthleteId == nil)
            }
        }
        .padding(Constants.Design.padding)
        .background(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .fill(Color.backgroundSecondary)
        )
    }
    
    private var timerControlsView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Main Controls
            HStack(spacing: Constants.Design.componentSpacing) {
                Button(stopWatchManager.state.isRunning ? "Stop" : "Start") {
                    if stopWatchManager.state.isRunning {
                        stopWatchManager.stop()
                    } else {
                        stopWatchManager.start()
                    }
                }
                .buttonStyle(.borderedProminent)
                
                Button("Reset") {
                    stopWatchManager.reset()
                }
                .buttonStyle(.bordered)
            }
            
            // Split Distance Selection
            HStack(spacing: Constants.Design.componentSpacing) {
                Text("Split Distance:")
                    .bodyMedium()
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                ForEach(SplitDistance.allCases, id: \.self) { distance in
                    Button(action: {
                        stopWatchManager.config.defaultSplitDistance = distance
                    }) {
                        Text(distance.displayName)
                            .caption()
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(stopWatchManager.config.defaultSplitDistance == distance ? Color.interactivePrimary : Color.backgroundSecondary)
                            )
                            .foregroundColor(stopWatchManager.config.defaultSplitDistance == distance ? .white : .textPrimary)
                    }
                    .minimumHitTarget()
                }
            }
        }
        .padding(Constants.Design.padding)
    }
    
    private var noSessionView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "stopwatch")
                    .font(.system(size: 64))
                    .foregroundColor(.textSecondary)
                
                Text("No Active Session")
                    .titleLarge()
                    .foregroundColor(.textPrimary)
                
                Text("Create a new session to start timing athletes")
                    .bodyMedium()
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            Button("Create Session") {
                showingSessionEditor = true
            }
            .buttonStyle(.borderedProminent)
            .padding(.bottom, Constants.Design.padding)
        }
        .padding(Constants.Design.padding)
    }
}

struct AthleteSplitsCard: View {
    let athlete: StopWatchAthlete
    @State private var isExpanded = false
    
    var body: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Header
            Button(action: { isExpanded.toggle() }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(athlete.code)
                            .titleMedium()
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text(athlete.name)
                            .caption()
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(athlete.totalSplits) splits")
                            .caption()
                            .foregroundColor(.textSecondary)
                        
                        if athlete.averagePace > 0 {
                            Text(String(format: "%.1fs/100m", athlete.averagePace))
                                .caption()
                                .foregroundColor(.textSecondary)
                        }
                    }
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Splits List (when expanded)
            if isExpanded {
                VStack(spacing: 8) {
                    ForEach(Array(athlete.splits.enumerated()), id: \.element.id) { index, split in
                        HStack {
                            Text("\(index + 1)")
                                .caption()
                                .foregroundColor(.textSecondary)
                                .frame(width: 30, alignment: .leading)
                            
                            Text(split.formattedSplitTime)
                                .bodyMedium()
                                .fontWeight(.medium)
                                .foregroundColor(.textPrimary)
                            
                            Spacer()
                            
                            Text(split.formattedPace)
                                .caption()
                                .foregroundColor(.textSecondary)
                            
                            if let delta = split.deltaToTargetFormatted {
                                Text(delta)
                                    .caption()
                                    .foregroundColor(delta.hasPrefix("+") ? .danger : .success)
                                    .frame(width: 50, alignment: .trailing)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding(Constants.Design.padding)
        .background(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .fill(Color.backgroundSecondary)
        )
        .withAthleteCardAccessibility(
            athleteCode: athlete.code,
            athleteName: athlete.name,
            totalSplits: athlete.totalSplits,
            isExpanded: isExpanded
        )
    }
}

// MARK: - Accessibility Extensions

extension View {
    func withAthleteCardAccessibility(
        athleteCode: String,
        athleteName: String,
        totalSplits: Int,
        isExpanded: Bool
    ) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("\(athleteCode) - \(athleteName)")
            .accessibilityValue("\(totalSplits) splits, \(isExpanded ? "expanded" : "collapsed")")
            .accessibilityHint("Double tap to expand or collapse splits")
    }
}

// MARK: - TimeInterval Extension

extension TimeInterval {
    var formattedTime: String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        let milliseconds = Int((self.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
}

#Preview {
    StopWatchView()
}
