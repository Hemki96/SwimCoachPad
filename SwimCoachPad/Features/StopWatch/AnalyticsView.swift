import SwiftUI

struct AnalyticsView: View {
    @ObservedObject var stopWatchManager: StopWatchManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedAthleteId: UUID?
    @State private var selectedMetric = AnalyticsMetric.pace
    
    enum AnalyticsMetric: String, CaseIterable {
        case pace = "Pace"
        case consistency = "Consistency"
        case improvement = "Improvement"
        case heatmap = "Heatmap"
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with metric selection
                headerView
                
                // Content
                if let session = stopWatchManager.currentSession, !session.athletes.isEmpty {
                    contentView
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Analytics")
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
    
    private var headerView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Metric Picker
            Picker("Metric", selection: $selectedMetric) {
                ForEach(AnalyticsMetric.allCases, id: \.self) { metric in
                    Text(metric.rawValue).tag(metric)
                }
            }
            .pickerStyle(.segmented)
            
            // Session Summary
            if let session = stopWatchManager.currentSession {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.name)
                            .titleMedium()
                            .foregroundColor(.textPrimary)
                        
                        Text("\(session.athletes.count) Athletes • \(session.athletes.reduce(0) { $0 + $1.totalSplits }) Splits")
                            .caption()
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Session Duration")
                            .caption()
                            .foregroundColor(.textSecondary)
                        
                        Text(formatSessionDuration(session))
                            .titleSmall()
                            .foregroundColor(.textPrimary)
                    }
                }
            }
        }
        .padding(Constants.Design.padding)
        .background(Color.backgroundSecondary)
    }
    
    private var contentView: some View {
        ScrollView {
            VStack(spacing: Constants.Design.componentSpacing) {
                switch selectedMetric {
                case .pace:
                    paceAnalyticsView
                case .consistency:
                    consistencyAnalyticsView
                case .improvement:
                    improvementAnalyticsView
                case .heatmap:
                    heatmapAnalyticsView
                }
            }
            .padding(Constants.Design.padding)
        }
    }
    
    private var paceAnalyticsView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Overall Statistics
            overallPaceStatsView
            
            // Athlete Comparison
            athletePaceComparisonView
            
            // Pace Distribution
            paceDistributionView
        }
    }
    
    private var overallPaceStatsView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            Text("Overall Pace Statistics")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: Constants.Design.componentSpacing) {
                AnalyticsStatCard(
                    title: "Average Pace",
                    value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.averagePace }.reduce(0, +) / Double(stopWatchManager.analytics.count),
                    format: .pace,
                    color: .interactivePrimary
                )
                
                AnalyticsStatCard(
                    title: "Best Pace",
                    value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.bestPace }.min() ?? 0,
                    format: .pace,
                    color: .success
                )
                
                AnalyticsStatCard(
                    title: "Worst Pace",
                    value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.worstPace }.max() ?? 0,
                    format: .pace,
                    color: .danger
                )
                
                AnalyticsStatCard(
                    title: "Pace Range",
                    value: stopWatchManager.analytics.isEmpty ? 0 : (stopWatchManager.analytics.map { $0.worstPace }.max() ?? 0) - (stopWatchManager.analytics.map { $0.bestPace }.min() ?? 0),
                    format: .pace,
                    color: .warning
                )
            }
        }
        .padding(Constants.Design.padding)
        .background(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .fill(Color.backgroundSecondary)
        )
    }
    
    private var athletePaceComparisonView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            Text("Athlete Pace Comparison")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            ForEach(stopWatchManager.currentSession?.athletes ?? [], id: \.id) { athlete in
                AthletePaceRow(athlete: athlete)
            }
        }
        .padding(Constants.Design.padding)
        .background(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .fill(Color.backgroundSecondary)
        )
    }
    
    private var paceDistributionView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            Text("Pace Distribution")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            if !stopWatchManager.analytics.isEmpty {
                PaceDistributionChart(data: stopWatchManager.analytics.map { $0.averagePace })
                    .frame(height: 200)
            } else {
                Text("No data available")
                    .foregroundColor(.textSecondary)
                    .frame(height: 200)
            }
        }
        .padding(Constants.Design.padding)
        .background(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .fill(Color.backgroundSecondary)
        )
    }
    
    private var consistencyAnalyticsView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Standard Deviation Analysis
            VStack(spacing: Constants.Design.componentSpacing) {
                Text("Consistency Analysis")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: Constants.Design.componentSpacing) {
                                    AnalyticsStatCard(
                    title: "Avg Std Dev",
                    value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.standardDeviation }.reduce(0, +) / Double(stopWatchManager.analytics.count),
                    format: .pace,
                    color: .interactivePrimary
                )
                    
                    AnalyticsStatCard(
                        title: "Most Consistent",
                        value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.consistencyScore }.max() ?? 0,
                        format: .percentage,
                        color: .success
                    )
                    
                    AnalyticsStatCard(
                        title: "Least Consistent",
                        value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.consistencyScore }.min() ?? 0,
                        format: .percentage,
                        color: .danger
                    )
                    
                    AnalyticsStatCard(
                        title: "Negative Splits",
                        value: Double(stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.negativeSplitCount }.reduce(0, +)),
                        format: .count,
                        color: .warning
                    )
                }
            }
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(Color.backgroundSecondary)
            )
            
            // Consistency by Athlete
            VStack(spacing: Constants.Design.componentSpacing) {
                Text("Consistency by Athlete")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                ForEach(stopWatchManager.currentSession?.athletes ?? [], id: \.id) { athlete in
                    AthleteConsistencyRow(athlete: athlete)
                }
            }
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(Color.backgroundSecondary)
            )
        }
    }
    
    private var improvementAnalyticsView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Improvement Trends
            VStack(spacing: Constants.Design.componentSpacing) {
                Text("Improvement Trends")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: Constants.Design.componentSpacing) {
                    AnalyticsStatCard(
                        title: "Most Improved",
                        value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.consistencyScore }.max() ?? 0,
                        format: .percentage,
                        color: .success
                    )
                    
                    AnalyticsStatCard(
                        title: "Avg Improvement",
                        value: stopWatchManager.analytics.isEmpty ? 0 : stopWatchManager.analytics.map { $0.consistencyScore }.reduce(0, +) / Double(stopWatchManager.analytics.count),
                        format: .percentage,
                        color: .interactivePrimary
                    )
                }
            }
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(Color.backgroundSecondary)
            )
            
            // Improvement by Athlete
            VStack(spacing: Constants.Design.componentSpacing) {
                Text("Improvement by Athlete")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                ForEach(stopWatchManager.currentSession?.athletes ?? [], id: \.id) { athlete in
                    AthleteImprovementRow(athlete: athlete)
                }
            }
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(Color.backgroundSecondary)
            )
        }
    }
    
    private var heatmapAnalyticsView: some View {
        VStack(spacing: Constants.Design.componentSpacing) {
            // Heatmap Selection
            VStack(spacing: Constants.Design.componentSpacing) {
                Text("Performance Heatmap")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                if let selectedAthlete = stopWatchManager.currentSession?.athletes.first(where: { $0.id == selectedAthleteId }) {
                    AthleteHeatmapView(athlete: selectedAthlete)
                        .frame(height: 300)
                } else {
                    Text("Select an athlete to view heatmap")
                        .foregroundColor(.textSecondary)
                        .frame(height: 300)
                }
            }
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(Color.backgroundSecondary)
            )
            
            // Athlete Selection for Heatmap
            VStack(spacing: Constants.Design.componentSpacing) {
                Text("Select Athlete")
                    .titleMedium()
                    .foregroundColor(.textPrimary)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: Constants.Design.componentSpacing) {
                    ForEach(stopWatchManager.currentSession?.athletes ?? [], id: \.id) { athlete in
                        AthleteHeatmapButton(
                            athlete: athlete,
                            isSelected: selectedAthleteId == athlete.id
                        ) {
                            selectedAthleteId = athlete.id
                        }
                    }
                }
            }
            .padding(Constants.Design.padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(Color.backgroundSecondary)
            )
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "chart.bar")
                .font(.system(size: 64))
                .foregroundColor(.textSecondary)
            
            Text("No Analytics Available")
                .titleLarge()
                .foregroundColor(.textPrimary)
            
            Text("Start a session and record some splits to see analytics")
                .bodyMedium()
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
            
            Spacer()
        }
        .padding(Constants.Design.padding)
    }
}

// MARK: - Supporting Views

struct AnalyticsStatCard: View {
    let title: String
    let value: Double
    let format: AnalyticsFormat
    let color: Color
    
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
        VStack(spacing: 8) {
            Text(title)
                .caption()
                .foregroundColor(.textSecondary)
            
            Text(formattedValue)
                .titleMedium()
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(Constants.Design.padding)
        .background(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .fill(Color.backgroundPrimary)
        )
    }
}

struct AthletePaceRow: View {
    let athlete: StopWatchAthlete
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(athlete.code)
                    .titleSmall()
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text(athlete.name)
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                if athlete.averagePace > 0 {
                    Text(String(format: "%.1fs/100m", athlete.averagePace))
                        .titleSmall()
                        .foregroundColor(.textPrimary)
                }
                
                if athlete.bestPace > 0 {
                    Text("Best: \(String(format: "%.1fs", athlete.bestPace))")
                        .caption()
                        .foregroundColor(.success)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AthleteConsistencyRow: View {
    let athlete: StopWatchAthlete
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(athlete.code)
                    .titleSmall()
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text(athlete.name)
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(String(format: "%.1f%%", athlete.consistencyScore))")
                    .titleSmall()
                    .foregroundColor(.textPrimary)
                
                Text("SD: \(String(format: "%.2fs", athlete.standardDeviation))")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AthleteImprovementRow: View {
    let athlete: StopWatchAthlete
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(athlete.code)
                    .titleSmall()
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text(athlete.name)
                    .caption()
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(String(format: "%.1f%%", athlete.consistencyScore))")
                    .titleSmall()
                    .foregroundColor(athlete.consistencyScore > 50 ? .success : .danger)
                
                Text("\(athlete.negativeSplitCount) neg splits")
                    .caption()
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AthleteHeatmapButton: View {
    let athlete: StopWatchAthlete
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(athlete.code)
                    .titleSmall()
                    .fontWeight(.bold)
                    .foregroundColor(isSelected ? .white : .textPrimary)
                
                Text("\(athlete.totalSplits) splits")
                    .caption()
                    .foregroundColor(isSelected ? .white.opacity(0.8) : .textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.interactivePrimary : Color.backgroundPrimary)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PaceDistributionChart: View {
    let data: [Double]
    
    var body: some View {
        // Simple bar chart implementation
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(Array(data.enumerated()), id: \.offset) { index, value in
                VStack {
                    Rectangle()
                        .fill(Color.interactivePrimary)
                        .frame(height: max(10, CGFloat(value) * 100))
                    
                    Text("\(index)")
                        .caption()
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(.top, 20)
    }
}

struct AthleteHeatmapView: View {
    let athlete: StopWatchAthlete
    
    var body: some View {
        VStack(spacing: 8) {
            Text("\(athlete.code) - Performance Heatmap")
                .titleSmall()
                .foregroundColor(.textPrimary)
            
            // Simple heatmap grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 10), spacing: 2) {
                ForEach(0..<athlete.splits.count, id: \.self) { index in
                    let split = athlete.splits[index]
                    let normalizedPace = (split.pace - athlete.bestPace) / max(1, athlete.worstPace - athlete.bestPace)
                    let color = Color.interpolate(
                        from: .success,
                        to: .danger,
                        fraction: normalizedPace
                    )
                    
                    Rectangle()
                        .fill(color)
                        .frame(height: 20)
                        .overlay(
                            Text("\(index + 1)")
                                .caption()
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                        )
                }
            }
        }
    }
}

// MARK: - Helper Functions

private func formatSessionDuration(_ session: StopWatchSession) -> String {
    guard let startTime = session.startTime,
          let endTime = session.endTime else {
        return "00:00"
    }
    
    let duration = endTime.timeIntervalSince(startTime)
    let minutes = Int(duration) / 60
    let seconds = Int(duration) % 60
    return String(format: "%02d:%02d", minutes, seconds)
}

// MARK: - Color Extension

extension Color {
    static func interpolate(from: Color, to: Color, fraction: Double) -> Color {
        let clampedFraction = max(0, min(1, fraction))
        return clampedFraction < 0.5 ? from : to
    }
}

#Preview {
    AnalyticsView(stopWatchManager: {
        let manager = StopWatchManager()
        manager.createSession(
            name: "Test Session",
            athletes: [
                StopWatchAthlete(name: "John Doe", code: "JD", lane: 1, targetPace: 60),
                StopWatchAthlete(name: "Jane Smith", code: "JS", lane: 2, targetPace: 65)
            ]
        )
        return manager
    }())
}
