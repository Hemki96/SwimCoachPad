import SwiftUI

struct TrainingControls: View {
    @ObservedObject var clockManager: TrainingClockManager
    @State private var showingIntervalAdjustment = false
    @State private var adjustmentAmount = 5
    
    var body: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Main Control Buttons
            HStack(spacing: Constants.Design.componentSpacing) {
                // Start/Pause Button
                Button(action: {
                    if clockManager.trainingState == .running {
                        clockManager.pause()
                    } else {
                        clockManager.start()
                    }
                }) {
                    HStack {
                        Image(systemName: clockManager.trainingState == .running ? "pause.fill" : "play.fill")
                        Text(clockManager.trainingState == .running ? "Pause" : "Start")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(clockManager.currentSession == nil)
                .accessibilityLabel(clockManager.trainingState == .running ? "Pause training" : "Start training")
                
                // Reset Button
                Button(action: {
                    clockManager.reset()
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Reset")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(clockManager.trainingState == .idle)
                .accessibilityLabel("Reset training")
            }
            
            // Secondary Controls
            HStack(spacing: Constants.Design.componentSpacing) {
                // Skip Button
                Button(action: {
                    clockManager.skipRepeat()
                }) {
                    HStack {
                        Image(systemName: "forward.fill")
                        Text("Skip")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(clockManager.trainingState == .idle)
                .accessibilityLabel("Skip to next repetition")
                
                // Interval Adjustment
                Button(action: {
                    showingIntervalAdjustment = true
                }) {
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                        Text("±\(adjustmentAmount)s")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(clockManager.trainingState == .idle)
                .accessibilityLabel("Adjust interval by \(adjustmentAmount) seconds")
            }
            
            // Quick Interval Adjustments
            if clockManager.trainingState == .running {
                HStack(spacing: Constants.Design.componentSpacing) {
                    Button(action: {
                        clockManager.adjustInterval(by: -adjustmentAmount)
                    }) {
                        HStack {
                            Image(systemName: "minus.circle.fill")
                            Text("-\(adjustmentAmount)s")
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityLabel("Decrease interval by \(adjustmentAmount) seconds")
                    
                    Button(action: {
                        clockManager.adjustInterval(by: adjustmentAmount)
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("+\(adjustmentAmount)s")
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityLabel("Increase interval by \(adjustmentAmount) seconds")
                }
            }
            
            // Multi-Group Controls (if applicable)
            if clockManager.isMultiGroup {
                multiGroupControls
            }
            
            // Status Indicators
            statusIndicators
        }
        .sheet(isPresented: $showingIntervalAdjustment) {
            IntervalAdjustmentView(
                currentInterval: clockManager.currentSeries?.intervalSec ?? 60,
                adjustmentAmount: $adjustmentAmount
            )
        }
    }
    
    // MARK: - Multi-Group Controls
    
    private var multiGroupControls: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            Text("Groups")
                .titleSmall()
                .foregroundColor(.textSecondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Constants.Design.componentSpacing) {
                    ForEach(clockManager.currentSession?.groups ?? [], id: \.id) { group in
                    let index = clockManager.currentSession?.groups.firstIndex(where: { $0.id == group.id }) ?? 0
                        GroupControlButton(
                            group: group,
                            isActive: index == clockManager.currentGroupIndex,
                            onTap: {
                                clockManager.switchGroup(index)
                            }
                        )
                    }
                }
                .padding(.horizontal, Constants.Design.padding)
            }
        }
    }
    
    // MARK: - Status Indicators
    
    private var statusIndicators: some View {
        HStack {
            // Auto-Save Indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(clockManager.config.autoSave ? Color.success : Color.neutral)
                    .frame(width: 8, height: 8)
                
                Text("Auto-Save")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            // Audio/Haptic Indicator
            HStack(spacing: 4) {
                Image(systemName: clockManager.config.audioEnabled ? "speaker.wave.2.fill" : "speaker.slash")
                    .font(.caption)
                    .foregroundColor(clockManager.config.audioEnabled ? .success : .neutral)
                
                Text("Audio")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            HStack(spacing: 4) {
                Image(systemName: clockManager.config.hapticEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash")
                    .font(.caption)
                    .foregroundColor(clockManager.config.hapticEnabled ? .success : .neutral)
                
                Text("Haptic")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, Constants.Design.padding)
    }
}

// MARK: - Supporting Views

struct GroupControlButton: View {
    let group: TrainingGroup
    let isActive: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(group.name)
                    .titleSmall()
                    .foregroundColor(isActive ? .white : .textPrimary)
                
                Text("\(group.intervalSec)s")
                    .caption()
                    .foregroundColor(isActive ? .white.opacity(0.8) : .textSecondary)
            }
            .frame(width: 80, height: 60)
            .background(isActive ? Color.interactivePrimary : Color.backgroundSecondary)
            .cornerRadius(Constants.Design.cornerRadius)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("Switch to group \(group.name)")
        .accessibilityValue(isActive ? "Currently active" : "Inactive")
    }
}

struct IntervalAdjustmentView: View {
    let currentInterval: Int
    @Binding var adjustmentAmount: Int
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: Constants.Design.sectionSpacing) {
                Text("Current Interval: \(currentInterval)s")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                VStack(alignment: .leading, spacing: Constants.Design.componentSpacing) {
                    Text("Adjustment Amount")
                        .titleSmall()
                        .foregroundColor(.textSecondary)
                    
                    Picker("Adjustment", selection: $adjustmentAmount) {
                        Text("5 seconds").tag(5)
                        Text("10 seconds").tag(10)
                        Text("15 seconds").tag(15)
                        Text("30 seconds").tag(30)
                    }
                    .pickerStyle(.segmented)
                }
                
                Text("Changes will apply from the next repetition")
                    .caption()
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding(Constants.Design.padding)
            .navigationTitle("Interval Adjustment")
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

#Preview {
    TrainingControls(clockManager: {
        let manager = TrainingClockManager()
        manager.createSession(
            name: "Test Session",
            series: [
                TrainingSeries(
                    label: "Warm-up",
                    repeats: 4,
                    intervalSec: 60
                )
            ],
            groups: [
                TrainingGroup(name: "Group A", intervalSec: 60),
                TrainingGroup(name: "Group B", intervalSec: 75)
            ]
        )
        return manager
    }())
    .padding()
}
