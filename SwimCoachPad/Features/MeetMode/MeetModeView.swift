import SwiftUI

struct MeetModeView: View {
    @StateObject private var meetModeManager = MeetModeManager()
    @State private var showingMeetEditor = false
    @State private var showingEventEditor = false
    @State private var showingHeatEditor = false
    @State private var showingAthleteEditor = false
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header (minimal)
                headerView
                    .frame(height: 100) // Fixed minimal height
                
                // Tab Navigation (minimal)
                tabNavigation
                    .frame(height: 50) // Fixed minimal height
                
                // Content based on selected tab (maximized)
                TabView(selection: $selectedTab) {
                    setupView
                        .tag(0)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    timingView
                        .tag(1)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    resultsView
                        .tag(2)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    historyView
                        .tag(3)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Meet Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Settings") {
                        // TODO: Show settings
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle()) // Force full screen on iPad
        .sheet(isPresented: $showingMeetEditor) {
            MeetEditorView(meetModeManager: meetModeManager)
        }
        .sheet(isPresented: $showingEventEditor) {
            EventEditorView(meetModeManager: meetModeManager)
        }
        .sheet(isPresented: $showingHeatEditor) {
            HeatEditorView(meetModeManager: meetModeManager)
        }
        .sheet(isPresented: $showingAthleteEditor) {
            MeetModeAthleteEditorView(meetModeManager: meetModeManager)
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 12) {
            if let currentMeet = meetModeManager.state.currentMeet {
                VStack(alignment: .leading, spacing: 4) {
                    Text(currentMeet.name)
                        .titleLarge()
                    
                    HStack {
                        Text(currentMeet.formattedDate)
                            .bodyMedium()
                        
                        if let location = currentMeet.location {
                            Text("•")
                                .foregroundColor(.textSecondary)
                            Text(location)
                                .bodyMedium()
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("No Meet Selected")
                    .titleLarge()
                    .foregroundColor(.textSecondary)
            }
            
            // Quick Actions
            HStack(spacing: 12) {
                Button("Create Meet") {
                    showingMeetEditor = true
                }
                .buttonStyle(.bordered)
                
                if meetModeManager.state.currentMeet != nil {
                    Button("Add Event") {
                        showingEventEditor = true
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Add Heat") {
                        showingHeatEditor = true
                    }
                    .buttonStyle(.bordered)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color.backgroundPrimary)
    }
    
    // MARK: - Tab Navigation
    private var tabNavigation: some View {
        HStack(spacing: 0) {
            ForEach(["Setup", "Timing", "Results", "History"], id: \.self) { tab in
                Button(action: {
                    withAnimation {
                        selectedTab = ["Setup", "Timing", "Results", "History"].firstIndex(of: tab) ?? 0
                    }
                }) {
                    Text(tab)
                        .bodyMedium()
                        .foregroundColor(selectedTab == ["Setup", "Timing", "Results", "History"].firstIndex(of: tab) ? .white : .textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedTab == ["Setup", "Timing", "Results", "History"].firstIndex(of: tab) ? Color.interactivePrimary : Color.clear)
                        )
                }
                .minimumHitTarget()
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
        .background(Color.backgroundPrimary)
    }
    
    // MARK: - Setup View
    private var setupView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if let currentMeet = meetModeManager.state.currentMeet {
                    // Meet Info Card
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Meet Information")
                                .titleMedium()
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Events")
                                        .caption()
                                        .foregroundColor(.textSecondary)
                                    Text("\(currentMeet.totalEvents)")
                                        .titleMedium()
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing) {
                                    Text("Results")
                                        .caption()
                                        .foregroundColor(.textSecondary)
                                    Text("\(currentMeet.totalResults)")
                                        .titleMedium()
                                }
                            }
                        }
                    }
                    
                    // Events List
                    if !currentMeet.events.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Events")
                                        .titleMedium()
                                    
                                    Spacer()
                                    
                                    Button("Add Event") {
                                        showingEventEditor = true
                                    }
                                    .buttonStyle(.bordered)
                                }
                                
                                ForEach(currentMeet.events) { event in
                                    EventRowView(event: event, meetModeManager: meetModeManager)
                                }
                            }
                        }
                    } else {
                        Card {
                            VStack(spacing: 12) {
                                Text("No Events")
                                    .titleMedium()
                                    .foregroundColor(.textSecondary)
                                
                                Text("Create your first event to get started")
                                    .bodyMedium()
                                    .foregroundColor(.textSecondary)
                                
                                Button("Add Event") {
                                    showingEventEditor = true
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .padding()
                        }
                    }
                } else {
                    // No Meet Selected
                    Card {
                        VStack(spacing: 16) {
                            Text("No Meet Selected")
                                .titleMedium()
                                .foregroundColor(.textSecondary)
                            
                            Text("Create a new meet to get started with timing and results")
                                .bodyMedium()
                                .foregroundColor(.textSecondary)
                            
                            Button("Create Meet") {
                                showingMeetEditor = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding()
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Timing View
    private var timingView: some View {
        VStack(spacing: 16) {
            if let currentHeat = meetModeManager.state.currentHeat {
                // Timer Display
                VStack(spacing: 8) {
                    Text(meetModeManager.formattedCurrentTime)
                        .largeDisplayTimer()
                        .foregroundColor(meetModeManager.state.isTiming ? .interactivePrimary : .textPrimary)
                    
                    if meetModeManager.state.isTiming {
                        Text("Timing in Progress")
                            .bodyMedium()
                            .foregroundColor(.success)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.backgroundSecondary)
                )
                
                // Lane Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                    ForEach(currentHeat.lanes) { lane in
                        LaneView(lane: lane, meetModeManager: meetModeManager)
                    }
                }
                
                // Controls
                HStack(spacing: 16) {
                    Button(meetModeManager.state.isTiming ? "Stop" : "Start") {
                        if meetModeManager.state.isTiming {
                            meetModeManager.stopTiming()
                        } else {
                            meetModeManager.startTiming()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!meetModeManager.isReadyToStart && !meetModeManager.state.isTiming)
                    
                    if meetModeManager.state.isTiming {
                        Button("Add Split") {
                            if let selectedLane = meetModeManager.selectedLane,
                               let event = meetModeManager.state.currentEvent {
                                let nextSplit = getNextSplitDistance(for: selectedLane, event: event)
                                meetModeManager.addSplit(for: selectedLane.id, distance: nextSplit)
                            }
                        }
                        .buttonStyle(.bordered)
                        .disabled(!meetModeManager.canAddSplit)
                    }
                    
                    Spacer()
                    
                    Button("Show Results") {
                        meetModeManager.showResults()
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                // No Heat Selected
                VStack(spacing: 16) {
                    Text("No Heat Selected")
                        .titleMedium()
                        .foregroundColor(.textSecondary)
                    
                    Text("Select a heat to begin timing")
                        .bodyMedium()
                        .foregroundColor(.textSecondary)
                    
                    Button("Add Heat") {
                        showingHeatEditor = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
        .padding()
    }
    
    // MARK: - Results View
    private var resultsView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if let currentHeat = meetModeManager.state.currentHeat {
                    ForEach(currentHeat.lanes.filter { $0.isOccupied }) { lane in
                        ResultCardView(lane: lane, meetModeManager: meetModeManager)
                    }
                } else {
                    Card {
                        VStack(spacing: 16) {
                            Text("No Results")
                                .titleMedium()
                                .foregroundColor(.textSecondary)
                            
                            Text("Complete a heat to see results")
                                .bodyMedium()
                                .foregroundColor(.textSecondary)
                        }
                        .padding()
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - History View
    private var historyView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Athletes List
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Athletes")
                                .titleMedium()
                            
                            Spacer()
                            
                            Button("Add Athlete") {
                                showingAthleteEditor = true
                            }
                            .buttonStyle(.bordered)
                        }
                        
                        ForEach(meetModeManager.athletes) { athlete in
                            AthleteHistoryRowView(athlete: athlete, meetModeManager: meetModeManager)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Helper Methods
    private func getNextSplitDistance(for lane: MeetLane, event: MeetEvent) -> Int {
        guard let result = lane.result else { return 25 }
        
        let completedSplits = result.splits.map { $0.distance }
        let availableSplits = meetModeManager.state.splitDistances
        
        return availableSplits.first { !completedSplits.contains($0) } ?? event.distance
    }
}

// MARK: - Supporting Views

struct EventRowView: View {
    let event: MeetEvent
    let meetModeManager: MeetModeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(event.displayName)
                    .titleMedium()
                
                Spacer()
                
                Text("\(event.totalLanes) lanes")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            if !event.heats.isEmpty {
                ForEach(event.heats) { heat in
                    HStack {
                        Text(heat.displayName)
                            .bodyMedium()
                        
                        Spacer()
                        
                        Text("\(heat.activeLanes.count) athletes")
                            .caption()
                            .foregroundColor(.textSecondary)
                    }
                    .padding(.leading)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.backgroundSecondary)
        )
        .onTapGesture {
            meetModeManager.selectEvent(event)
        }
    }
}

struct LaneView: View {
    let lane: MeetLane
    let meetModeManager: MeetModeManager
    
    var body: some View {
        VStack(spacing: 8) {
            Text("Lane \(lane.number)")
                .caption()
                .foregroundColor(.textSecondary)
            
            if let athlete = lane.athlete {
                Text(athlete.code)
                    .titleMedium()
                
                if let result = lane.result {
                    Text(result.formattedTotalTime)
                        .bodyMedium()
                        .foregroundColor(result.status == .finished ? .success : .textSecondary)
                } else {
                    Text("Ready")
                        .bodyMedium()
                        .foregroundColor(.textSecondary)
                }
                            } else {
                    Text("Empty")
                        .bodyMedium()
                        .foregroundColor(.textSecondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(lane.id == meetModeManager.state.selectedLaneId ? Color.interactiveSecondary : Color.backgroundSecondary)
        )
        .onTapGesture {
            meetModeManager.selectLane(lane.id)
        }
    }
}

struct ResultCardView: View {
    let lane: MeetLane
    let meetModeManager: MeetModeManager
    
    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Lane \(lane.number)")
                        .titleMedium()
                    
                    Spacer()
                    
                    if let athlete = lane.athlete {
                        Text(athlete.code)
                            .bodyMedium()
                    }
                }
                
                if let result = lane.result {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Total Time")
                                .caption()
                                .foregroundColor(.textSecondary)
                            
                            Spacer()
                            
                            Text(result.formattedTotalTime)
                                .titleMedium()
                        }
                        
                        if !result.splits.isEmpty {
                            Text("Splits")
                                .caption()
                                .foregroundColor(.textSecondary)
                            
                            ForEach(result.splits) { split in
                                HStack {
                                    Text("\(split.distance)m")
                                        .caption()
                                        .foregroundColor(.textSecondary)
                                    
                                    Spacer()
                                    
                                    Text(split.formattedTime)
                                        .bodyMedium()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

struct AthleteHistoryRowView: View {
    let athlete: MeetAthlete
    let meetModeManager: MeetModeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(athlete.name)
                    .titleMedium()
                
                Spacer()
                
                Text(athlete.code)
                    .bodyMedium()
            }
            
            if !athlete.personalBests.isEmpty {
                Text("Personal Bests")
                    .caption()
                    .foregroundColor(.textSecondary)
                
                ForEach(athlete.personalBests.prefix(3)) { pb in
                    HStack {
                        Text("\(pb.distance)m \(pb.stroke.shortName)")
                            .caption()
                            .foregroundColor(.textSecondary)
                        
                        Spacer()
                        
                        Text(pb.formattedTime)
                            .bodyMedium()
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.backgroundSecondary)
        )
    }
}

// MARK: - Accessibility Extensions

extension MeetModeView {
    var accessibilityDescription: String {
        if let currentMeet = meetModeManager.state.currentMeet {
            return "Meet Mode for \(currentMeet.name) with \(currentMeet.totalEvents) events"
        } else {
            return "Meet Mode - No meet selected"
        }
    }
}

extension LaneView {
    var accessibilityDescription: String {
        if let athlete = lane.athlete {
            return "Lane \(lane.number) with athlete \(athlete.name) (\(athlete.code))"
        } else {
            return "Lane \(lane.number) - Empty"
        }
    }
}
