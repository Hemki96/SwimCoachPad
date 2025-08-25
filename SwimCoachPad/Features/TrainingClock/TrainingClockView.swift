import SwiftUI

struct TrainingClockView: View {
    @StateObject private var clockManager = TrainingClockManager()
    @State private var showingSessionEditor = false
    @State private var showingSeriesEditor = false
    @State private var selectedSeriesIndex: Int?
    @State private var isMultiGroupMode = false
    @State private var showingFullscreen = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: Constants.Design.sectionSpacing) {
                // Session Header
                if let session = clockManager.currentSession {
                    SessionHeaderView(
                        session: session,
                        clockManager: clockManager,
                        onEditSession: {
                            showingSessionEditor = true
                        }
                    )
                } else {
                    // No Session State
                    NoSessionView(
                        onCreateSession: {
                            showingSessionEditor = true
                        }
                    )
                }
                
                // Main Content
                if clockManager.currentSession != nil {
                    if isMultiGroupMode && clockManager.isMultiGroup {
                        MultiTimerView(clockManager: clockManager)
                    } else {
                        SingleTimerView(clockManager: clockManager)
                    }
                }
                
                Spacer()
            }
            .padding(Constants.Design.padding)
            .background(Color.backgroundPrimary)
            .navigationTitle("Training Clock")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if clockManager.currentSession != nil {
                        Button(action: {
                            showingSessionEditor = true
                        }) {
                            Image(systemName: "pencil")
                                .font(.title2)
                        }
                        .accessibilityLabel("Edit session")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if clockManager.currentSession != nil {
                        HStack {
                            // Fullscreen button
                            Button(action: {
                                showingFullscreen = true
                            }) {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .font(.title2)
                                    .foregroundColor(.interactivePrimary)
                            }
                            .accessibilityLabel("Vollbild-Modus")
                            
                            // Multi-group toggle
                            if clockManager.isMultiGroup {
                                Button(action: {
                                    isMultiGroupMode.toggle()
                                }) {
                                    Image(systemName: isMultiGroupMode ? "person.3.fill" : "person.3")
                                        .font(.title2)
                                        .foregroundColor(isMultiGroupMode ? .interactivePrimary : .textSecondary)
                                }
                                .accessibilityLabel("Toggle multi-group mode")
                            }
                            
                            // Series editor
                            Button(action: {
                                showingSeriesEditor = true
                            }) {
                                Image(systemName: "list.bullet")
                                    .font(.title2)
                            }
                            .accessibilityLabel("Edit series")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingSessionEditor) {
                SessionEditorView(clockManager: clockManager)
            }
            .sheet(isPresented: $showingSeriesEditor) {
                SeriesListView(clockManager: clockManager)
            }
            .fullScreenCover(isPresented: $showingFullscreen) {
                if clockManager.isMultiGroup {
                    MultiGroupFullscreenView(clockManager: clockManager)
                } else {
                    FullscreenTrainingClockView(clockManager: clockManager)
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Single Timer View

struct SingleTimerView: View {
    @ObservedObject var clockManager: TrainingClockManager
    
    var body: some View {
        VStack(spacing: Constants.Design.sectionSpacing) {
            // Big Clock Display
            BigClockView(clockManager: clockManager)
            
            // Training Controls
            TrainingControls(clockManager: clockManager)
        }
    }
}

// MARK: - Session Header View

struct SessionHeaderView: View {
    let session: TrainingSession
    @ObservedObject var clockManager: TrainingClockManager
    let onEditSession: () -> Void
    
    var body: some View {
        Card {
            VStack(spacing: Constants.Design.componentSpacing) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.name)
                            .titleLarge()
                            .foregroundColor(.textPrimary)
                        
                        Text(session.date, style: .date)
                            .bodySmall()
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    Button(action: onEditSession) {
                        Image(systemName: "pencil.circle.fill")
                            .font(.title2)
                            .foregroundColor(.interactivePrimary)
                    }
                    .accessibilityLabel("Edit session")
                }
                
                // Session Stats
                HStack(spacing: Constants.Design.componentSpacing) {
                    StatCard(
                        title: "Series",
                        value: "\(session.series.count)",
                        icon: "list.bullet"
                    )
                    
                    StatCard(
                        title: "Groups",
                        value: "\(session.groups.count)",
                        icon: "person.3"
                    )
                    
                    StatCard(
                        title: "Total Time",
                        value: formatTotalTime(),
                        icon: "clock"
                    )
                }
            }
        }
        .withSessionHeaderAccessibility(
            sessionName: session.name,
            seriesCount: session.series.count,
            groupCount: session.groups.count
        )
    }
    
    private func formatTotalTime() -> String {
        let totalSeconds = session.series.reduce(0) { total, series in
            total + (series.repeats * series.intervalSec)
        }
        
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        
        if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "\(seconds)s"
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.textSecondary)
            
            Text(value)
                .titleSmall()
                .foregroundColor(.textPrimary)
            
            Text(title)
                .caption()
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .fill(Color.backgroundSecondary)
        )
    }
}

// MARK: - No Session View

struct NoSessionView: View {
    let onCreateSession: () -> Void
    
    var body: some View {
        Card {
            VStack(spacing: Constants.Design.componentSpacing) {
                Image(systemName: "stopwatch")
                    .font(.system(size: 60))
                    .foregroundColor(.interactivePrimary)
                
                Text("No Training Session")
                    .titleLarge()
                    .foregroundColor(.textPrimary)
                
                Text("Create a new training session to get started")
                    .bodyMedium()
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                
                PrimaryButton(
                    "Create Session",
                    isEnabled: true,
                    isLoading: false
                ) {
                    onCreateSession()
                }
            }
        }
        .withNoSessionAccessibility()
    }
}

// MARK: - Session Editor View

struct SessionEditorView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @Environment(\.dismiss) private var dismiss
    @State private var sessionName = ""
    @State private var series: [TrainingSeries] = []
    @State private var groups: [TrainingGroup] = []
    @State private var showingAddSeries = false
    @State private var showingAddGroup = false
    
    init(clockManager: TrainingClockManager) {
        self.clockManager = clockManager
        if let session = clockManager.currentSession {
            self._sessionName = State(initialValue: session.name)
            self._series = State(initialValue: session.series)
            self._groups = State(initialValue: session.groups)
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Session Information")) {
                    TextField("Session Name", text: $sessionName)
                        .textFieldStyle(.roundedBorder)
                }
                
                Section(header: Text("Training Series")) {
                    ForEach(Array(series.enumerated()), id: \.element.id) { index, seriesItem in
                        SeriesRowView(
                            series: seriesItem,
                            onEdit: {
                                editSeries(at: index)
                            },
                            onDelete: {
                                deleteSeries(at: index)
                            }
                        )
                    }
                    .onMove { from, to in
                        series.move(fromOffsets: from, toOffset: to)
                    }
                    
                    Button(action: {
                        showingAddSeries = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.success)
                            Text("Add Series")
                                .foregroundColor(.success)
                        }
                    }
                }
                
                Section(header: Text("Training Groups"), footer: Text("Groups allow parallel training with different intervals")) {
                    ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
                        GroupRowView(
                            group: group,
                            onEdit: {
                                editGroup(at: index)
                            },
                            onDelete: {
                                deleteGroup(at: index)
                            }
                        )
                    }
                    .onMove { from, to in
                        groups.move(fromOffsets: from, toOffset: to)
                    }
                    
                    Button(action: {
                        showingAddGroup = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.success)
                            Text("Add Group")
                                .foregroundColor(.success)
                        }
                    }
                }
            }
            .navigationTitle("Edit Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSession()
                    }
                    .disabled(sessionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .sheet(isPresented: $showingAddSeries) {
            AddSeriesView { newSeries in
                series.append(newSeries)
            }
        }
        .sheet(isPresented: $showingAddGroup) {
            AddGroupView { newGroup in
                groups.append(newGroup)
            }
        }
    }
    
    private func editSeries(at index: Int) {
        // TODO: Implement series editing
    }
    
    private func deleteSeries(at index: Int) {
        series.remove(at: index)
    }
    
    private func editGroup(at index: Int) {
        // TODO: Implement group editing
    }
    
    private func deleteGroup(at index: Int) {
        groups.remove(at: index)
    }
    
    private func saveSession() {
        let session = TrainingSession(
            name: sessionName.trimmingCharacters(in: .whitespacesAndNewlines),
            series: series,
            groups: groups
        )
        clockManager.loadSession(session)
        dismiss()
    }
}

// MARK: - Series List View

struct SeriesListView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @Environment(\.dismiss) private var dismiss
    @State private var series: [TrainingSeries]
    @State private var showingAddSeries = false
    @State private var editingSeriesIndex: Int?
    
    init(clockManager: TrainingClockManager) {
        self.clockManager = clockManager
        self._series = State(initialValue: clockManager.currentSession?.series ?? [])
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(Array(series.enumerated()), id: \.element.id) { index, seriesItem in
                    SeriesRowView(
                        series: seriesItem,
                        onEdit: {
                            editingSeriesIndex = index
                        },
                        onDelete: {
                            deleteSeries(at: index)
                        }
                    )
                }
                .onMove { from, to in
                    series.move(fromOffsets: from, toOffset: to)
                }
                
                Button(action: {
                    showingAddSeries = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.success)
                        Text("Add Series")
                            .foregroundColor(.success)
                    }
                }
            }
            .navigationTitle("Training Series")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .navigationBarItems(
                leading: Button("Cancel") {
                    dismiss()
                },
                trailing: Button("Save") {
                    saveSeries()
                }
            )
        }
        .sheet(isPresented: $showingAddSeries) {
            AddSeriesView { newSeries in
                series.append(newSeries)
            }
        }
        .sheet(item: $editingSeriesIndex) { index in
            SeriesEditor(
                series: series[index],
                clockManager: clockManager,
                onSave: { updatedSeries in
                    series[index] = updatedSeries
                }
            )
        }
    }
    
    private func deleteSeries(at index: Int) {
        series.remove(at: index)
    }
    
    private func saveSeries() {
        if var session = clockManager.currentSession {
            session.series = series
            clockManager.loadSession(session)
        }
        dismiss()
    }
}

struct SeriesRowView: View {
    let series: TrainingSeries
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(series.label)
                    .titleSmall()
                    .foregroundColor(.textPrimary)
                
                Text("\(series.repeats) × \(series.intervalSec)s")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundColor(.interactivePrimary)
            }
            .accessibilityLabel("Edit series \(series.label)")
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.danger)
            }
            .accessibilityLabel("Delete series \(series.label)")
        }
        .withSeriesRowAccessibility(seriesName: series.label)
    }
}

struct AddSeriesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var label = ""
    @State private var repeats = "4"
    @State private var intervalSec = "60"
    @State private var targetPaceSec = ""
    @State private var restSec = ""
    let onAdd: (TrainingSeries) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Series Information")) {
                    TextField("Series Label", text: $label)
                        .textFieldStyle(.roundedBorder)
                    
                    HStack {
                        Text("Repeats")
                        Spacer()
                        TextField("Count", text: $repeats)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                    }
                    
                    HStack {
                        Text("Interval")
                        Spacer()
                        TextField("Seconds", text: $intervalSec)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                        Text("sec")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("Optional Settings")) {
                    HStack {
                        Text("Target Pace")
                        Spacer()
                        TextField("Optional", text: $targetPaceSec)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                        Text("sec")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Rest Time")
                        Spacer()
                        TextField("Optional", text: $restSec)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                        Text("sec")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Add Series")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let series = TrainingSeries(
                            label: label.trimmingCharacters(in: .whitespacesAndNewlines),
                            repeats: Int(repeats) ?? 4,
                            intervalSec: Int(intervalSec) ?? 60,
                            targetPaceSec: Int(targetPaceSec),
                            restSec: Int(restSec)
                        )
                        onAdd(series)
                        dismiss()
                    }
                    .disabled(label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - Accessibility Extensions

extension View {
    func withSessionHeaderAccessibility(sessionName: String, seriesCount: Int, groupCount: Int) -> some View {
        self.accessibilityElement(children: .combine)
        .accessibilityLabel("Session header for \(sessionName)")
        .accessibilityValue("\(seriesCount) series, \(groupCount) groups")
    }
    
    func withNoSessionAccessibility() -> some View {
        self.accessibilityElement(children: .combine)
        .accessibilityLabel("No training session")
        .accessibilityHint("Double tap to create a new training session")
    }
    
    func withSeriesRowAccessibility(seriesName: String) -> some View {
        self.accessibilityElement(children: .combine)
        .accessibilityLabel("Series \(seriesName)")
        .accessibilityHint("Swipe left to edit or delete this series")
    }
}

// MARK: - Extensions for Sheet Presentation

extension Int: Identifiable {
    public var id: Int { self }
}

#Preview {
    TrainingClockView()
}
