import SwiftUI

struct AthletesGridView: View {
    @ObservedObject var stopWatchManager: StopWatchManager
    
    @State private var showingSplitEditor = false
    @State private var showingAthleteEditor = false
    @State private var selectedAthlete: StopWatchAthlete?
    
    private let columns = [
        GridItem(.adaptive(minimum: 120, maximum: 150), spacing: 12)
    ]
    
    var body: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            sessionHeader
            athletesGrid
            undoButton
        }
        .padding()
        .sheet(isPresented: $showingSplitEditor) {
            if let athlete = selectedAthlete {
                SplitEditorView(
                    stopWatchManager: stopWatchManager,
                    athlete: athlete,
                    onSave: { split in
                        // TODO: Implement proper split saving
                        // For now, just close the editor
                    }
                )
            }
        }
        .sheet(isPresented: $showingAthleteEditor) {
            if let athlete = selectedAthlete {
                Text("Athlete Editor for \(athlete.name)")
                    .padding()
            }
        }
    }
    
    private var sessionHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let session = stopWatchManager.currentSession {
                Text(session.name)
                    .titleMedium()
                    .foregroundColor(Color.textPrimary)
                
                HStack {
                    Text("Athletes: \(session.athletes.count)")
                        .caption()
                        .foregroundColor(Color.textSecondary)
                    
                    Spacer()
                    
                    if stopWatchManager.state.isRunning {
                        Text("Running")
                            .caption()
                            .foregroundColor(Color.success)
                    }
                }
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(Constants.Design.cornerRadius)
    }
    
    private var athletesGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(stopWatchManager.activeAthletes) { athlete in
                    AthleteTileView(
                        athlete: athlete,
                        isRunning: stopWatchManager.state.isRunning,
                        onTap: {
                            handleAthleteTap(athlete)
                        },
                        onLongPress: {
                            handleAthleteLongPress(athlete)
                        }
                    )
                    .contextMenu {
                        Button("Edit Athlete") {
                            selectedAthlete = athlete
                            showingAthleteEditor = true
                        }
                        Button("Add Split") {
                            selectedAthlete = athlete
                            showingSplitEditor = true
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var undoButton: some View {
        HStack {
            if stopWatchManager.state.canUndo {
                Button("Undo Last Action") {
                    stopWatchManager.undoLastAction()
                }
                .buttonStyle(SecondaryButtonStyle())
            }
            
            Spacer()
            
            Button("Settings") {
                // TODO: Show settings
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .padding(.horizontal)
    }
    
    private func handleAthleteTap(_ athlete: StopWatchAthlete) {
        stopWatchManager.stopAthleteTimer(athleteId: athlete.id)
    }
    
    private func handleAthleteLongPress(_ athlete: StopWatchAthlete) {
        selectedAthlete = athlete
        showingSplitEditor = true
    }
}

struct AthleteTileView: View {
    let athlete: StopWatchAthlete
    let isRunning: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Text(athlete.code)
                    .font(.title)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                
                Text("Lane \(athlete.lane)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Circle()
                    .fill(statusColor)
                    .frame(width: 12, height: 12)
                
                if let lastSplit = athlete.splits.last {
                    Text(formatSplitTime(lastSplit.totalTime))
                        .font(.caption)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    Text("--:--")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 120, height: 140)
            .background(Color(.systemBackground))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.systemGray4), lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture {
            onLongPress()
        }
    }
    
    private var statusColor: Color {
        if athlete.splits.isEmpty {
            return .gray
        } else {
            return .green
        }
    }
    
    private func formatSplitTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let hundredths = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
}

#Preview {
    AthletesGridView(stopWatchManager: {
        let manager = StopWatchManager()
        manager.createSession(name: "Test Session", athletes: [
            StopWatchAthlete(name: "John", code: "JOH", lane: 1),
            StopWatchAthlete(name: "Jane", code: "JAN", lane: 2)
        ])
        return manager
    }())
}
