import SwiftUI

struct MeetModeTimingView: View {
    @ObservedObject var meetModeManager: MeetModeManager
    
    @State private var showingSplitEditor = false
    @State private var selectedLane: MeetLane?
    
    var body: some View {
        VStack(spacing: 16) {
            raceInfoHeader
            timingControls
            activeLanesView
            splitsDisplay
        }
        .padding()
        .sheet(isPresented: $showingSplitEditor) {
            if let lane = selectedLane {
                Text("Split Editor for Lane \(lane.number)")
                    .padding()
            }
        }
    }
    
    private var raceInfoHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let meet = meetModeManager.state.currentMeet {
                Text(meet.name)
                    .font(.title2)
                    .foregroundColor(.primary)
                
                if let event = meetModeManager.state.currentEvent {
                    Text("\(event.name)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private var timingControls: some View {
        HStack(spacing: 16) {
            Button("Start Race") {
                meetModeManager.startRace()
            }
            .buttonStyle(.borderedProminent)
            .disabled(meetModeManager.state.isTiming)
            
            Button("Finish Race") {
                meetModeManager.finishRace()
            }
            .buttonStyle(.bordered)
            .disabled(!meetModeManager.state.isTiming)
            
            Spacer()
            
            if meetModeManager.state.isTiming {
                Text(formatTime(meetModeManager.state.currentTime))
                    .font(.title)
                    .foregroundColor(.primary)
            }
        }
        .padding()
    }
    
    private var activeLanesView: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 12)
            ], spacing: 12) {
                ForEach(meetModeManager.activeLanes) { lane in
                    LaneTileView(
                        lane: lane,
                        isTiming: meetModeManager.state.isTiming,
                        isSelected: meetModeManager.state.selectedLaneId == lane.id,
                        onTap: {
                            meetModeManager.state.selectedLaneId = lane.id
                        },
                        onLongPress: {
                            selectedLane = lane
                            showingSplitEditor = true
                        }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var splitsDisplay: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Splits")
                .font(.headline)
                .foregroundColor(.primary)
            
            if let selectedLane = meetModeManager.selectedLane,
               let result = selectedLane.result {
                ForEach(result.splits) { split in
                    HStack {
                        Text("\(split.distance)m")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(formatTime(split.splitTime))
                            .font(.caption)
                            .foregroundColor(.primary)
                        
                        let pace = split.pace
                        Text("\(Int(pace))s/100m")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            } else {
                Text("Select a lane to view splits")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let hundredths = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
}

struct LaneTileView: View {
    let lane: MeetLane
    let isTiming: Bool
    let isSelected: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Text("Lane \(lane.number)")
                    .font(.title2)
                    .foregroundColor(.primary)
                
                if let athlete = lane.athlete {
                    Text(athlete.name)
                        .font(.caption)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(athlete.code)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                } else {
                    Text("No Athlete")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Circle()
                    .fill(statusColor)
                    .frame(width: 12, height: 12)
                
                if let result = lane.result {
                    Text(formatTime(result.totalTime ?? 0))
                        .font(.caption)
                        .foregroundColor(.primary)
                } else if isTiming {
                    Text("--:--")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text("Ready")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 150, height: 120)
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
        if lane.result != nil {
            return .green
        } else if isTiming {
            return .orange
        } else {
            return .gray
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let hundredths = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
}

#Preview {
    MeetModeTimingView(meetModeManager: MeetModeManager())
}
