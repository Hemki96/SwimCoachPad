import SwiftUI

struct SeriesEditor: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var clockManager: TrainingClockManager
    
    @State private var label = ""
    @State private var repeats = 1
    @State private var intervalSec = 60
    @State private var targetPaceSec: String = ""
    @State private var restSec: String = ""
 
    @State private var order = 1
    
    let series: TrainingSeries?
    let onSave: (TrainingSeries) -> Void
    
    init(series: TrainingSeries? = nil, clockManager: TrainingClockManager, onSave: @escaping (TrainingSeries) -> Void) {
        self.series = series
        self.clockManager = clockManager
        self.onSave = onSave
        
        if let series = series {
            _label = State(initialValue: series.label)
            _repeats = State(initialValue: series.repeats)
            _intervalSec = State(initialValue: series.intervalSec)
            _targetPaceSec = State(initialValue: series.targetPaceSec.map(String.init) ?? "")
            _restSec = State(initialValue: series.restSec.map(String.init) ?? "")

            _order = State(initialValue: series.order)
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Series Information")) {
                    TextField("Label (e.g., Warm-up, Main Set)", text: $label)
                    
                    Stepper("Repeats: \(repeats)", value: $repeats, in: 1...100)
                    
                    HStack {
                        Text("Interval")
                        Spacer()
                        Text("\(formatTime(TimeInterval(intervalSec)))")
                            .foregroundColor(.secondary)
                    }
                    
                    Stepper("Interval: \(intervalSec)s", value: $intervalSec, in: 10...3600, step: 5)
                }
                
                Section(header: Text("Optional Settings")) {
                    TextField("Target Pace (seconds/100m)", text: $targetPaceSec)
                        .keyboardType(.numberPad)
                    
                    TextField("Rest Time (seconds)", text: $restSec)
                        .keyboardType(.numberPad)
                    

                }
                
                Section(header: Text("Order"), footer: Text("Order determines the sequence of series in the session")) {
                    Stepper("Order: \(order)", value: $order, in: 1...50)
                }
                
                Section(header: Text("Preview")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Series: \(label)")
                            .font(.headline)
                        
                        Text("\(repeats) × \(formatTime(TimeInterval(intervalSec)))")
                            .font(.subheadline)
                        
                        if let targetPace = Int(targetPaceSec), targetPace > 0 {
                            Text("Target: \(targetPace)s/100m")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        if let rest = Int(restSec), rest > 0 {
                            Text("Rest: \(rest)s")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        

                        
                        Text("Total Time: \(formatTime(TimeInterval(intervalSec * repeats)))")
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(series == nil ? "New Series" : "Edit Series")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSeries()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
    
    private var isValid: Bool {
        !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        repeats > 0 &&
        intervalSec > 0
    }
    
    private func saveSeries() {
        guard isValid else { return }
        
        let newSeries = TrainingSeries(
            id: series?.id ?? UUID(),
            label: label.trimmingCharacters(in: .whitespacesAndNewlines),
            repeats: repeats,
            intervalSec: intervalSec,
            targetPaceSec: Int(targetPaceSec),
            restSec: Int(restSec),

            order: order
        )
        
        onSave(newSeries)
        dismiss()
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    SeriesEditor(
        clockManager: TrainingClockManager(),
        onSave: { _ in }
    )
}
