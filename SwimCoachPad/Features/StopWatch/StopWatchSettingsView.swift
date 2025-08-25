import SwiftUI

struct StopWatchSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var config: StopWatchConfig
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Display Settings")) {
                    Stepper("Max Athletes per Row: \(config.maxAthletesPerRow)", value: $config.maxAthletesPerRow, in: 2...6)
                    
                    Picker("Split Distance", selection: $config.defaultSplitDistance) {
                        Text("25m").tag(SplitDistance.twentyFive)
                        Text("50m").tag(SplitDistance.fifty)
                        Text("100m").tag(SplitDistance.hundred)
                    }
                    .pickerStyle(.segmented)
                    
                    Stepper("Timer Precision: \(config.timerPrecision, specifier: "%.2f")s", value: $config.timerPrecision, in: 0.01...1.0, step: 0.01)
                }
                
                Section(header: Text("Auto-Assignment")) {
                    Toggle("Auto-Assign to Current Repeat", isOn: $config.autoAssignToCurrentRepeat)
                    
                    Toggle("Show Delta to Target", isOn: $config.showDeltaToTarget)
                    
                    if config.showDeltaToTarget {
                        Toggle("Color Code Deltas", isOn: $config.colorCodeDeltas)
                    }
                }
                
                Section(header: Text("Error Correction")) {
                    Stepper("Undo Timeout: \(config.undoTimeout)s", value: $config.undoTimeout, in: 5...30, step: 5)
                    
                    Toggle("Confirm Deletions", isOn: $config.confirmDeletions)
                    
                    Toggle("Validate Split Sums", isOn: $config.validateSplitSums)
                    
                    if config.validateSplitSums {
                        Stepper("Split Tolerance: \(config.splitTolerance, specifier: "%.2f")s", value: $config.splitTolerance, in: 0.01...1.0, step: 0.01)
                    }
                }
                
                Section(header: Text("Feedback")) {
                    Toggle("Haptic Feedback", isOn: $config.enableHapticFeedback)
                    
                    Toggle("Audio Feedback", isOn: $config.enableAudioFeedback)
                    
                    if config.enableAudioFeedback {
                        Toggle("Start/Stop Beeps", isOn: $config.startStopBeeps)
                        Toggle("Split Beeps", isOn: $config.splitBeeps)
                    }
                }
                
                Section(header: Text("Performance")) {
                    Toggle("Auto-Save Sessions", isOn: $config.autoSaveSessions)
                    
                    if config.autoSaveSessions {
                        Stepper("Auto-Save Interval: \(config.autoSaveInterval)s", value: $config.autoSaveInterval, in: 10...300, step: 10)
                    }
                    
                    Toggle("Background Timer", isOn: $config.backgroundTimer)
                    
                    Toggle("Optimize for Large Groups", isOn: $config.optimizeForLargeGroups)
                }
                
                Section(header: Text("Analytics")) {
                    Toggle("Calculate Variance", isOn: $config.calculateVariance)
                    
                    Toggle("Detect Negative Splits", isOn: $config.detectNegativeSplits)
                    
                    Toggle("Generate Heatmaps", isOn: $config.generateHeatmaps)
                    
                    if config.generateHeatmaps {
                        Picker("Heatmap Thresholds", selection: $config.heatmapThresholds) {
                            Text("Conservative").tag(HeatmapThresholds.conservative)
                            Text("Standard").tag(HeatmapThresholds.standard)
                            Text("Aggressive").tag(HeatmapThresholds.aggressive)
                        }
                    }
                }
                
                Section(header: Text("Accessibility")) {
                    Toggle("VoiceOver Announcements", isOn: $config.voiceOverAnnouncements)
                    
                    Toggle("Large Hit Targets", isOn: $config.largeHitTargets)
                    
                    Toggle("High Contrast Mode", isOn: $config.highContrastMode)
                    
                    Toggle("Reduce Motion", isOn: $config.reduceMotion)
                }
            }
            .navigationTitle("StopWatch Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button("Reset to Defaults") {
                        config = StopWatchConfig()
                    }
                }
            }
        }
    }
}

#Preview {
    StopWatchSettingsView(config: .constant(StopWatchConfig()))
}
