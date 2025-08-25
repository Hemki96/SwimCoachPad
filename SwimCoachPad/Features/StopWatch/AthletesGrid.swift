import SwiftUI

struct AthletesGrid: View {
    @ObservedObject var stopWatchManager: StopWatchManager
    @State private var showingAthleteEditor = false
    @State private var selectedAthleteId: UUID?
    
    var body: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Grid Header
            HStack {
                Text("Athletes")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text("\(stopWatchManager.activeAthletes.count) Active")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            // Athletes Grid
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: Constants.Design.componentSpacing), count: stopWatchManager.config.maxAthletesPerRow),
                spacing: Constants.Design.componentSpacing
            ) {
                ForEach(stopWatchManager.activeAthletes) { athlete in
                    AthleteTile(
                        athlete: athlete,
                        isSelected: stopWatchManager.state.selectedAthleteId == athlete.id,
                        onTap: {
                            stopWatchManager.tapAthlete(athlete.id)
                        },
                        onLongPress: {
                            stopWatchManager.longPressAthlete(athlete.id)
                        },
                        onEdit: {
                            selectedAthleteId = athlete.id
                            showingAthleteEditor = true
                        }
                    )
                }
            }
            
            // Instructions
            if stopWatchManager.state.isRunning {
                VStack(spacing: 8) {
                    Text("Tap: Stop Split")
                        .caption()
                        .foregroundColor(.textSecondary)
                    
                    Text("Long Press: Add Split")
                        .caption()
                        .foregroundColor(.textSecondary)
                }
                .padding(.top, Constants.Design.componentSpacing)
            }
        }
        .sheet(isPresented: $showingAthleteEditor) {
            if let athleteId = selectedAthleteId,
               let athlete = stopWatchManager.activeAthletes.first(where: { $0.id == athleteId }) {
                AthleteEditorView(athlete: athlete) { updatedAthlete in
                    // Update athlete in session
                    if let session = stopWatchManager.currentSession {
                        var updatedSession = session
                        if let index = updatedSession.athletes.firstIndex(where: { $0.id == athleteId }) {
                            updatedSession.athletes[index] = updatedAthlete
                            stopWatchManager.currentSession = updatedSession
                        }
                    }
                }
            }
        }
    }
}

struct AthleteTile: View {
    let athlete: StopWatchAthlete
    let isSelected: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void
    let onEdit: () -> Void
    
    @State private var showingSplitDetails = false
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                // Athlete Code and Name
                VStack(spacing: 4) {
                    Text(athlete.code)
                        .titleLarge()
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                    
                    Text(athlete.name)
                        .caption()
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
                
                // Lane Number
                Text("Lane \(athlete.lane)")
                    .caption()
                    .foregroundColor(.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.backgroundSecondary)
                    )
                
                // Current Repeat
                if athlete.currentRepeatIndex > 0 {
                    Text("Wdh \(athlete.currentRepeatIndex)")
                        .caption()
                        .foregroundColor(.interactivePrimary)
                        .fontWeight(.medium)
                }
                
                // Last Split Time
                if let lastSplit = athlete.currentSplit {
                    VStack(spacing: 2) {
                        Text("Last Split")
                            .caption()
                            .foregroundColor(.textSecondary)
                        
                        Text(lastSplit.formattedSplitTime)
                            .titleSmall()
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)
                        
                        if let delta = lastSplit.deltaToTargetFormatted {
                            Text(delta)
                                .caption()
                                .foregroundColor(delta.hasPrefix("+") ? .danger : .success)
                        }
                        
                        if lastSplit.isNegativeSplit {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.caption)
                                .foregroundColor(.success)
                        }
                    }
                }
                
                // Total Splits
                Text("\(athlete.totalSplits) splits")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(isSelected ? Color.interactivePrimary.opacity(0.1) : Color.backgroundSecondary)
                    .overlay(
                        RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                            .stroke(isSelected ? Color.interactivePrimary : Color.clear, lineWidth: 2)
                    )
            )
            .shadow(
                color: .black.opacity(Constants.Design.shadowOpacity),
                radius: Constants.Design.shadowRadius,
                x: Constants.Design.shadowOffset.width,
                y: Constants.Design.shadowOffset.height
            )
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture {
            onLongPress()
        }
        .contextMenu {
            Button("Edit Athlete") {
                onEdit()
            }
            
            Button("View Splits") {
                showingSplitDetails = true
            }
            
            if let targetPace = athlete.targetPace {
                Button("Target: \(targetPace)s/100m") {
                    // Show target pace info
                }
                .disabled(true)
            }
        }
        .sheet(isPresented: $showingSplitDetails) {
            SplitsDetailView(athlete: athlete)
        }
        .withAthleteTileAccessibility(
            athleteCode: athlete.code,
            athleteName: athlete.name,
            lane: athlete.lane,
            currentRepeat: athlete.currentRepeatIndex,
            totalSplits: athlete.totalSplits
        )
        .minimumHitTarget()
        .dynamicTypeSupport()
    }
}

struct AthleteEditorView: View {
    let athlete: StopWatchAthlete
    let onSave: (StopWatchAthlete) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var code: String
    @State private var lane: String
    @State private var targetPace: String
    @State private var notes: String
    
    init(athlete: StopWatchAthlete, onSave: @escaping (StopWatchAthlete) -> Void) {
        self.athlete = athlete
        self.onSave = onSave
        self._name = State(initialValue: athlete.name)
        self._code = State(initialValue: athlete.code)
        self._lane = State(initialValue: String(athlete.lane))
        self._targetPace = State(initialValue: athlete.targetPace.map(String.init) ?? "")
        self._notes = State(initialValue: athlete.notes ?? "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Athlete Information")) {
                    TextField("Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Code", text: $code)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.characters)
                    
                    HStack {
                        Text("Lane")
                        Spacer()
                        TextField("Lane", text: $lane)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                    }
                }
                
                Section(header: Text("Target Pace")) {
                    HStack {
                        TextField("Target Pace", text: $targetPace)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                        Text("seconds/100m")
                            .foregroundColor(.textSecondary)
                    }
                }
                
                Section(header: Text("Notes")) {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Athlete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveAthlete()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        Int(lane) != nil
    }
    
    private func saveAthlete() {
        let updatedAthlete = StopWatchAthlete(
            id: athlete.id,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            code: code.trimmingCharacters(in: .whitespacesAndNewlines),
            lane: Int(lane) ?? athlete.lane,
            targetPace: Int(targetPace),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        onSave(updatedAthlete)
        dismiss()
    }
}

struct SplitsDetailView: View {
    let athlete: StopWatchAthlete
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Splits")) {
                    ForEach(Array(athlete.splits.enumerated()), id: \.element.id) { index, split in
                        SplitRowView(split: split, index: index)
                    }
                }
                
                Section(header: Text("Analytics")) {
                    AnalyticsRowView(title: "Average Pace", value: athlete.averagePace, format: .pace)
                    AnalyticsRowView(title: "Best Pace", value: athlete.bestPace, format: .pace)
                    AnalyticsRowView(title: "Worst Pace", value: athlete.worstPace, format: .pace)
                    AnalyticsRowView(title: "Standard Deviation", value: athlete.standardDeviation, format: .pace)
                    AnalyticsRowView(title: "Consistency Score", value: athlete.consistencyScore, format: .percentage)
                    AnalyticsRowView(title: "Negative Splits", value: Double(athlete.negativeSplitCount), format: .count)
                }
            }
            .navigationTitle("\(athlete.code) - Splits")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SplitRowView: View {
    let split: StopWatchSplit
    let index: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Split \(index + 1)")
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(split.formattedSplitTime)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
            }
            
            HStack {
                Text("Total: \(split.formattedTotalTime)")
                    .caption()
                    .foregroundColor(.textSecondary)
                
                Spacer()
                
                Text("Pace: \(split.formattedPace)")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            if let delta = split.deltaToTargetFormatted {
                HStack {
                    Text("Δ Target: \(delta)")
                        .caption()
                        .foregroundColor(delta.hasPrefix("+") ? .danger : .success)
                    
                    Spacer()
                    
                    if split.isNegativeSplit {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.caption)
                            Text("Negative Split")
                                .caption()
                        }
                        .foregroundColor(.success)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AnalyticsRowView: View {
    let title: String
    let value: Double
    let format: AnalyticsFormat
    
    enum AnalyticsFormat {
        case pace
        case percentage
        case count
        case time
    }
    
    var formattedValue: String {
        switch format {
        case .pace:
            let minutes = Int(value) / 60
            let seconds = Int(value) % 60
            let hundredths = Int((value.truncatingRemainder(dividingBy: 1)) * 100)
            return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
        case .percentage:
            return String(format: "%.1f%%", value)
        case .count:
            return String(format: "%.0f", value)
        case .time:
            let minutes = Int(value) / 60
            let seconds = Int(value) % 60
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text(formattedValue)
                .fontWeight(.medium)
                .foregroundColor(.textSecondary)
        }
    }
}

// MARK: - Accessibility Extensions

extension View {
    func withAthleteTileAccessibility(
        athleteCode: String,
        athleteName: String,
        lane: Int,
        currentRepeat: Int,
        totalSplits: Int
    ) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("Athlete \(athleteCode)")
            .accessibilityValue("\(athleteName), Lane \(lane), Repeat \(currentRepeat), \(totalSplits) splits")
            .accessibilityHint("Tap to stop split, long press to add split")
    }
}

#Preview {
    AthletesGrid(stopWatchManager: {
        let manager = StopWatchManager()
        manager.createSession(
            name: "Test Session",
            athletes: [
                StopWatchAthlete(name: "John Doe", code: "JD", lane: 1, targetPace: 60),
                StopWatchAthlete(name: "Jane Smith", code: "JS", lane: 2, targetPace: 65),
                StopWatchAthlete(name: "Bob Johnson", code: "BJ", lane: 3, targetPace: 70)
            ]
        )
        return manager
    }())
}
