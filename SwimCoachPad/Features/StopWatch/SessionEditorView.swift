import SwiftUI

struct StopWatchSessionEditorView: View {
    @ObservedObject var stopWatchManager: StopWatchManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var sessionName: String
    @State private var athletes: [StopWatchAthlete]
    @State private var showingAthleteEditor = false
    @State private var editingAthlete: StopWatchAthlete?
    @State private var showingAthletePicker = false
    
    init(stopWatchManager: StopWatchManager) {
        self.stopWatchManager = stopWatchManager
        self._sessionName = State(initialValue: stopWatchManager.currentSession?.name ?? "")
        self._athletes = State(initialValue: stopWatchManager.currentSession?.athletes ?? [])
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Session Info
                sessionInfoSection
                
                // Athletes List
                athletesSection
                
                Spacer()
            }
            .navigationTitle("Session Editor")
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
                    .disabled(!isValid)
                }
            }
        }
        .sheet(isPresented: $showingAthleteEditor) {
            if let athlete = editingAthlete {
                AthleteEditorView(athlete: athlete) { updatedAthlete in
                    updateAthlete(updatedAthlete)
                }
            }
        }
        .sheet(isPresented: $showingAthletePicker) {
            AthletePickerView { selectedAthletes in
                addAthletes(selectedAthletes)
            }
        }
    }
    
    private var sessionInfoSection: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Session Name")
                    .titleSmall()
                    .foregroundColor(.textPrimary)
                
                TextField("Enter session name", text: $sessionName)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.words)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Athletes")
                        .titleSmall()
                        .foregroundColor(.textPrimary)
                    
                    Text("\(athletes.count) selected")
                        .caption()
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                Button("Add Athletes") {
                    showingAthletePicker = true
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(Constants.Design.padding)
        .background(Color.backgroundSecondary)
    }
    
    private var athletesSection: some View {
        VStack(spacing: 0) {
            if athletes.isEmpty {
                emptyAthletesView
            } else {
                athletesListView
            }
        }
    }
    
    private var emptyAthletesView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "person.3")
                .font(.system(size: 48))
                .foregroundColor(.textSecondary)
            
            Text("No Athletes Added")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            Text("Add athletes to start timing")
                .bodyMedium()
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
            
            Button("Add Athletes") {
                showingAthletePicker = true
            }
            .buttonStyle(.bordered)
            
            Spacer()
        }
        .padding(Constants.Design.padding)
    }
    
    private var athletesListView: some View {
        List {
            ForEach(athletes) { athlete in
                StopWatchAthleteRowView(
                    athlete: athlete,
                    onEdit: {
                        editingAthlete = athlete
                        showingAthleteEditor = true
                    },
                    onDelete: {
                        deleteAthlete(athlete)
                    }
                )
            }
            .onMove { from, to in
                athletes.move(fromOffsets: from, toOffset: to)
            }
        }
        .listStyle(.plain)
    }
    
    private var isValid: Bool {
        !sessionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !athletes.isEmpty
    }
    
    private func saveSession() {
        let session = StopWatchSession(
            id: stopWatchManager.currentSession?.id ?? UUID(),
            name: sessionName.trimmingCharacters(in: .whitespacesAndNewlines),
            date: stopWatchManager.currentSession?.date ?? Date(),
            athletes: athletes,
            series: stopWatchManager.currentSession?.series ?? []
        )
        
        stopWatchManager.currentSession = session
        dismiss()
    }
    
    private func updateAthlete(_ updatedAthlete: StopWatchAthlete) {
        if let index = athletes.firstIndex(where: { $0.id == updatedAthlete.id }) {
            athletes[index] = updatedAthlete
        }
    }
    
    private func deleteAthlete(_ athlete: StopWatchAthlete) {
        athletes.removeAll { $0.id == athlete.id }
    }
    
    private func addAthletes(_ newAthletes: [StopWatchAthlete]) {
        // Filter out athletes that are already in the session
        let existingIds = Set(athletes.map { $0.id })
        let uniqueAthletes = newAthletes.filter { !existingIds.contains($0.id) }
        
        // Assign lanes if needed
        let athletesWithLanes = uniqueAthletes.enumerated().map { index, athlete in
            var updatedAthlete = athlete
            if updatedAthlete.lane == 0 {
                updatedAthlete.lane = athletes.count + index + 1
            }
            return updatedAthlete
        }
        
        athletes.append(contentsOf: athletesWithLanes)
    }
}

struct StopWatchAthleteRowView: View {
    let athlete: StopWatchAthlete
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: Constants.Design.componentSpacing) {
            // Athlete Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(athlete.code)
                        .titleSmall()
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                    
                    Text("Lane \(athlete.lane)")
                        .caption()
                        .foregroundColor(.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.backgroundSecondary)
                        )
                }
                
                Text(athlete.name)
                    .bodyMedium()
                    .foregroundColor(.textSecondary)
                
                if let targetPace = athlete.targetPace {
                    Text("Target: \(targetPace)s/100m")
                        .caption()
                        .foregroundColor(.textSecondary)
                }
            }
            
            Spacer()
            
            // Actions
            HStack(spacing: 8) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundColor(.interactivePrimary)
                }
                .minimumHitTarget()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundColor(.danger)
                }
                .minimumHitTarget()
            }
        }
        .padding(.vertical, 4)
        .withAthleteRowAccessibility(
            athleteCode: athlete.code,
            athleteName: athlete.name,
            lane: athlete.lane
        )
    }
}

struct AthletePickerView: View {
    let onSelect: ([StopWatchAthlete]) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedAthletes: Set<UUID> = []
    @State private var searchText = ""
    @State private var showingCreateAthlete = false
    
    // Mock data - in real app, this would come from Core Data
    private let availableAthletes: [StopWatchAthlete] = [
        StopWatchAthlete(name: "John Doe", code: "JD", lane: 1, targetPace: 60),
        StopWatchAthlete(name: "Jane Smith", code: "JS", lane: 2, targetPace: 65),
        StopWatchAthlete(name: "Bob Johnson", code: "BJ", lane: 3, targetPace: 70),
        StopWatchAthlete(name: "Alice Brown", code: "AB", lane: 4, targetPace: 68),
        StopWatchAthlete(name: "Charlie Wilson", code: "CW", lane: 5, targetPace: 72),
        StopWatchAthlete(name: "Diana Davis", code: "DD", lane: 6, targetPace: 63),
        StopWatchAthlete(name: "Edward Miller", code: "EM", lane: 7, targetPace: 75),
        StopWatchAthlete(name: "Fiona Garcia", code: "FG", lane: 8, targetPace: 67)
    ]
    
    private var filteredAthletes: [StopWatchAthlete] {
        if searchText.isEmpty {
            return availableAthletes
        } else {
            return availableAthletes.filter { athlete in
                athlete.name.localizedCaseInsensitiveContains(searchText) ||
                athlete.code.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.textSecondary)
                    
                    TextField("Search athletes", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(Constants.Design.padding)
                .background(Color.backgroundSecondary)
                
                // Athletes List
                List(filteredAthletes, selection: $selectedAthletes) { athlete in
                    AthleteSelectionRow(
                        athlete: athlete,
                        isSelected: selectedAthletes.contains(athlete.id)
                    ) {
                        if selectedAthletes.contains(athlete.id) {
                            selectedAthletes.remove(athlete.id)
                        } else {
                            selectedAthletes.insert(athlete.id)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Select Athletes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let selected = availableAthletes.filter { selectedAthletes.contains($0.id) }
                        onSelect(selected)
                        dismiss()
                    }
                    .disabled(selectedAthletes.isEmpty)
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button("New") {
                        showingCreateAthlete = true
                    }
                }
            }
        }
        .sheet(isPresented: $showingCreateAthlete) {
            CreateAthleteView { newAthlete in
                // In a real app, this would save to Core Data
                // For now, we'll just add it to the selection
                selectedAthletes.insert(newAthlete.id)
            }
        }
    }
}

struct AthleteSelectionRow: View {
    let athlete: StopWatchAthlete
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(athlete.code)
                            .titleSmall()
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Lane \(athlete.lane)")
                            .caption()
                            .foregroundColor(.textSecondary)
                    }
                    
                    Text(athlete.name)
                        .bodyMedium()
                        .foregroundColor(.textSecondary)
                    
                    if let targetPace = athlete.targetPace {
                        Text("Target: \(targetPace)s/100m")
                            .caption()
                            .foregroundColor(.textSecondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(isSelected ? .interactivePrimary : .textSecondary)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .withAthleteSelectionAccessibility(
            athleteCode: athlete.code,
            athleteName: athlete.name,
            isSelected: isSelected
        )
    }
}

struct CreateAthleteView: View {
    let onSave: (StopWatchAthlete) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var code = ""
    @State private var lane = ""
    @State private var targetPace = ""
    @State private var notes = ""
    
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
            .navigationTitle("New Athlete")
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
        let athlete = StopWatchAthlete(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            code: code.trimmingCharacters(in: .whitespacesAndNewlines),
            lane: Int(lane) ?? 1,
            targetPace: Int(targetPace),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        onSave(athlete)
        dismiss()
    }
}

// MARK: - Accessibility Extensions

extension View {
    func withAthleteRowAccessibility(
        athleteCode: String,
        athleteName: String,
        lane: Int
    ) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("\(athleteCode) - \(athleteName)")
            .accessibilityValue("Lane \(lane)")
            .accessibilityHint("Double tap to edit, swipe to delete")
    }
    
    func withAthleteSelectionAccessibility(
        athleteCode: String,
        athleteName: String,
        isSelected: Bool
    ) -> some View {
        self.accessibilityElement(children: .combine)
            .accessibilityLabel("\(athleteCode) - \(athleteName)")
            .accessibilityValue(isSelected ? "Selected" : "Not selected")
            .accessibilityHint("Double tap to select or deselect")
    }
}

#Preview {
    StopWatchSessionEditorView(stopWatchManager: StopWatchManager())
}
