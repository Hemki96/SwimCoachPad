import SwiftUI

struct SplitEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var stopWatchManager: StopWatchManager
    
    let athlete: StopWatchAthlete
    let onSave: (StopWatchSplit) -> Void
    
    @State private var splitTime: String = ""
    @State private var distance: SplitDistance = .fifty
    @State private var notes: String = ""
    @State private var showingError = false
    @State private var errorMessage = ""
    
    init(stopWatchManager: StopWatchManager, athlete: StopWatchAthlete, onSave: @escaping (StopWatchSplit) -> Void) {
        self.stopWatchManager = stopWatchManager
        self.athlete = athlete
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Athlete Information")) {
                    HStack {
                        Text("Athlete")
                        Spacer()
                        Text("\(athlete.name) (\(athlete.code))")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Lane")
                        Spacer()
                        Text("\(athlete.lane)")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("Split Information")) {
                    Picker("Distance", selection: $distance) {
                        Text("25m").tag(SplitDistance.twentyFive)
                        Text("50m").tag(SplitDistance.fifty)
                        Text("100m").tag(SplitDistance.hundred)
                    }
                    .pickerStyle(.segmented)
                    
                    TextField("Split Time (seconds)", text: $splitTime)
                        .keyboardType(.decimalPad)
                    
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
                
                Section(header: Text("Calculated Values")) {
                    if let time = Double(splitTime), time > 0 {
                        HStack {
                            Text("Pace per 100m")
                            Spacer()
                            Text("\(calculatePace(time: time, distance: distance), specifier: "%.1f")s")
                                .foregroundColor(.secondary)
                        }
                        
                        if let targetPace = athlete.targetPace {
                            let delta = calculatePace(time: time, distance: distance) - Double(targetPace)
                            HStack {
                                Text("Δ to Target")
                                Spacer()
                                Text(String(format: "%+.1fs", delta))
                                    .foregroundColor(deltaColor(delta))
                            }
                        }
                        
                        HStack {
                            Text("Total Time")
                            Spacer()
                            Text("\(time, specifier: "%.2f")s")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("Validation")) {
                    if let time = Double(splitTime), time > 0 {
                        let pace = calculatePace(time: time, distance: distance)
                        
                        if pace < 20 {
                            Label("Very fast pace - verify time", systemImage: "exclamationmark.triangle")
                                .foregroundColor(.orange)
                        } else if pace > 200 {
                            Label("Very slow pace - verify time", systemImage: "exclamationmark.triangle")
                                .foregroundColor(.orange)
                        } else {
                            Label("Pace looks reasonable", systemImage: "checkmark.circle")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            .navigationTitle("Add Split")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSplit()
                    }
                    .disabled(!isValid)
                }
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private var isValid: Bool {
        guard let time = Double(splitTime) else { return false }
        return time > 0 && time < 3600 // Between 0 and 1 hour
    }
    
    private func saveSplit() {
        guard isValid,
              let time = Double(splitTime) else {
            errorMessage = "Please enter a valid split time"
            showingError = true
            return
        }
        
        let pace = calculatePace(time: time, distance: distance)
        let targetPace = athlete.targetPace.map { Double($0) }
        let deltaToTarget = targetPace.map { pace - $0 }
        
        let split = StopWatchSplit(
            seriesIndex: 0, // This should come from context
            repeatIndex: 0, // This should come from context
            splitTime: time,
            totalTime: time, // This would be calculated from previous splits
            pace: pace,
            deltaToTarget: deltaToTarget,
            timestamp: Date(),
            isNegativeSplit: false // This would be calculated
        )
        
        onSave(split)
        dismiss()
    }
    
    private func calculatePace(time: Double, distance: SplitDistance) -> Double {
        let distanceInMeters: Double
        switch distance {
        case .twentyFive:
            distanceInMeters = 25
        case .fifty:
            distanceInMeters = 50
        case .hundred:
            distanceInMeters = 100
        }
        
        return (time / distanceInMeters) * 100
    }
    
    private func deltaColor(_ delta: Double) -> Color {
        if delta <= 0 {
            return .green
        } else if delta <= 5 {
            return .orange
        } else {
            return .red
        }
    }
}

#Preview {
    SplitEditorView(
        stopWatchManager: StopWatchManager(),
        athlete: StopWatchAthlete(name: "John Doe", code: "JD", lane: 1, targetPace: 60),
        onSave: { _ in }
    )
}
