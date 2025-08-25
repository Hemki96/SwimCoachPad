import SwiftUI

// MARK: - Meet Editor

struct MeetEditorView: View {
    @ObservedObject var meetModeManager: MeetModeManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var date = Date()
    @State private var location = ""
    @State private var poolLength = PoolLength.short
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Meet Information")) {
                    TextField("Meet Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    
                    TextField("Location (Optional)", text: $location)
                        .textFieldStyle(.roundedBorder)
                }
                
                Section(header: Text("Pool Configuration")) {
                    Picker("Pool Length", selection: $poolLength) {
                        Text("25m").tag(PoolLength.short)
                        Text("50m").tag(PoolLength.long)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
            }
            .navigationTitle("Create Meet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createMeet()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func createMeet() {
        let meetLocation = location.isEmpty ? nil : location
        meetModeManager.createMeet(name: name, date: date, location: meetLocation, poolLength: poolLength)
        if let lastMeet = meetModeManager.meets.last {
            meetModeManager.selectMeet(lastMeet)
        }
        dismiss()
    }
}

// MARK: - Event Editor

struct EventEditorView: View {
    @ObservedObject var meetModeManager: MeetModeManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var distance = 100
    @State private var stroke = Stroke.freestyle
    @State private var order = 1
    
    private let distances = [25, 50, 100, 200, 400, 800, 1500]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Event Information")) {
                    TextField("Event Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    Picker("Distance", selection: $distance) {
                        ForEach(distances, id: \.self) { distance in
                            Text("\(distance)m").tag(distance)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    Picker("Stroke", selection: $stroke) {
                        ForEach(Stroke.allCases, id: \.self) { stroke in
                            Text(stroke.rawValue).tag(stroke)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section(header: Text("Event Order")) {
                    Stepper("Order: \(order)", value: $order, in: 1...50)
                }
            }
            .navigationTitle("Create Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createEvent()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func createEvent() {
        meetModeManager.createEvent(name: name, distance: distance, stroke: stroke, order: order)
        dismiss()
    }
}

// MARK: - Heat Editor

struct HeatEditorView: View {
    @ObservedObject var meetModeManager: MeetModeManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var heatNumber = 1
    @State private var numberOfLanes = 8
    @State private var selectedAthletes: [Int: MeetAthlete?] = [:]
    
    private let maxLanes = 10
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Heat Configuration")) {
                    Stepper("Heat Number: \(heatNumber)", value: $heatNumber, in: 1...20)
                    
                    Stepper("Number of Lanes: \(numberOfLanes)", value: $numberOfLanes, in: 1...maxLanes)
                }
                
                Section(header: Text("Lane Assignments")) {
                    ForEach(1...numberOfLanes, id: \.self) { laneNumber in
                        LaneAssignmentRow(
                            laneNumber: laneNumber,
                            selectedAthlete: selectedAthletes[laneNumber] ?? nil,
                            athletes: meetModeManager.athletes,
                            onAthleteSelected: { athlete in
                                selectedAthletes[laneNumber] = athlete
                            },
                            onAthleteCleared: {
                                selectedAthletes[laneNumber] = nil
                            }
                        )
                    }
                }
            }
            .navigationTitle("Create Heat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createHeat()
                    }
                }
            }
        }
    }
    
    private func createHeat() {
        var lanes: [MeetLane] = []
        
        for laneNumber in 1...numberOfLanes {
            let athlete = selectedAthletes[laneNumber]
            let lane = MeetLane(number: laneNumber, athlete: athlete as? MeetAthlete)
            lanes.append(lane)
        }
        
        meetModeManager.createHeat(number: heatNumber, lanes: lanes)
        dismiss()
    }
}

// MARK: - Athlete Editor

struct MeetModeAthleteEditorView: View {
    @ObservedObject var meetModeManager: MeetModeManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var code = ""
    @State private var year: Int?
    @State private var showingYearPicker = false
    
    private var years: [Int] {
        let currentYear = Calendar.current.component(.year, from: Date())
        return Array((currentYear - 20)...(currentYear + 2))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Athlete Information")) {
                    TextField("Full Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Code", text: $code)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.characters)
                }
                
                Section(header: Text("Year of Birth")) {
                    HStack {
                        Text("Year")
                            .bodyMedium()
                        
                        Spacer()
                        
                        Button(year.map(String.init) ?? "Select Year") {
                            showingYearPicker = true
                        }
                        .foregroundColor(year != nil ? .textPrimary : .textSecondary)
                    }
                }
            }
            .navigationTitle("Add Athlete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addAthlete()
                    }
                    .disabled(name.isEmpty || code.isEmpty)
                }
            }
            .sheet(isPresented: $showingYearPicker) {
                YearPickerView(selectedYear: $year, years: years)
            }
        }
    }
    
    private func addAthlete() {
        meetModeManager.addAthlete(name: name, code: code, year: year)
        dismiss()
    }
}

// MARK: - Year Picker

struct YearPickerView: View {
    @Binding var selectedYear: Int?
    let years: [Int]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Button("No Year") {
                    selectedYear = nil
                    dismiss()
                }
                
                ForEach(years, id: \.self) { year in
                    Button(String(year)) {
                        selectedYear = year
                        dismiss()
                    }
                }
            }
            .navigationTitle("Select Year")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Split Distance Picker

struct SplitDistancePickerView: View {
    @Binding var selectedDistances: [Int]
    let availableDistances: [Int]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(availableDistances, id: \.self) { distance in
                    Button(action: {
                        if selectedDistances.contains(distance) {
                            selectedDistances.removeAll { $0 == distance }
                        } else {
                            selectedDistances.append(distance)
                        }
                    }) {
                        HStack {
                            Text("\(distance)m")
                                .bodyMedium()
                            
                            Spacer()
                            
                            if selectedDistances.contains(distance) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.interactivePrimary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Split Distances")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Results Detail View

struct ResultsDetailView: View {
    let lane: MeetLane
    let event: MeetEvent
    @ObservedObject var meetModeManager: MeetModeManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    if let result = lane.result {
                        // Result Summary
                        Card {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Result Summary")
                                        .titleMedium()
                                    
                                    Spacer()
                                    
                                    Tag(result.status.rawValue, color: .success)
                                }
                                
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Total Time")
                                            .caption()
                                            .foregroundColor(.textSecondary)
                                        Text(result.formattedTotalTime)
                                            .largeDisplayTimer()
                                            .foregroundColor(.textPrimary)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing) {
                                        Text("Pace")
                                            .caption()
                                            .foregroundColor(.textSecondary)
                                        Text(result.formattedPace)
                                            .titleMedium()
                                    }
                                }
                            }
                        }
                        
                        // Splits Detail
                        if !result.splits.isEmpty {
                            Card {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Splits")
                                        .titleMedium()
                                    
                                    ForEach(result.splits) { split in
                                        HStack {
                                            VStack(alignment: .leading) {
                                                Text("\(split.distance)m")
                                                    .bodyMedium()
                                                Text("Split: \(split.formattedSplitTime)")
                                                    .caption()
                                                    .foregroundColor(.textSecondary)
                                            }
                                            
                                            Spacer()
                                            
                                            VStack(alignment: .trailing) {
                                                Text(split.formattedTime)
                                                    .titleMedium()
                                                Text("Pace: \(split.formattedPace)")
                                                    .caption()
                                                    .foregroundColor(.textSecondary)
                                            }
                                        }
                                        .padding(.vertical, 4)
                                    }
                                }
                            }
                        }
                        
                        // Personal Best Check
                        if let athlete = lane.athlete {
                            let isPB = meetModeManager.checkPersonalBest(for: result, athlete: athlete, event: event)
                            
                            if isPB {
                                Card {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Image(systemName: "star.fill")
                                                .foregroundColor(.warning)
                                            Text("Personal Best!")
                                                .titleMedium()
                                                .foregroundColor(.warning)
                                        }
                                        
                                        Text("This is a new personal best for \(athlete.name) in \(event.displayName)")
                                            .bodyMedium()
                                            .foregroundColor(.textSecondary)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Result Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Accessibility Extensions

extension MeetEditorView {
    var accessibilityDescription: String {
        "Create new meet with name \(name) on \(date)"
    }
}

extension EventEditorView {
    var accessibilityDescription: String {
        "Create new event \(name) for \(distance) meters \(stroke.rawValue)"
    }
}

extension HeatEditorView {
    var accessibilityDescription: String {
        "Create heat number \(heatNumber) with \(numberOfLanes) lanes"
    }
}

extension MeetModeAthleteEditorView {
    var accessibilityDescription: String {
        "Add athlete \(name) with code \(code)"
    }
}

// MARK: - Supporting Views

struct LaneAssignmentRow: View {
    let laneNumber: Int
    let selectedAthlete: MeetAthlete?
    let athletes: [MeetAthlete]
    let onAthleteSelected: (MeetAthlete) -> Void
    let onAthleteCleared: () -> Void
    
    var body: some View {
        HStack {
            Text("Lane \(laneNumber)")
                .bodyMedium()
            
            Spacer()
            
            Menu {
                Button("Empty") {
                    onAthleteCleared()
                }
                
                ForEach(athletes) { athlete in
                    Button(athlete.name) {
                        onAthleteSelected(athlete)
                    }
                }
            } label: {
                Text(selectedAthlete?.code ?? "Empty")
                    .bodyMedium()
                    .foregroundColor(selectedAthlete != nil ? .textPrimary : .textSecondary)
            }
        }
    }
}
