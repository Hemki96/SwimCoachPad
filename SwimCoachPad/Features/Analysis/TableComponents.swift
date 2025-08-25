import SwiftUI

// MARK: - Analysis Table

struct AnalysisTable: View {
    let table: ReportTable
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(table.title)
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Header row
                    HStack(spacing: 0) {
                        ForEach(table.headers, id: \.self) { header in
                            Text(header)
                                .bodyMedium()
                                .fontWeight(.semibold)
                                .foregroundColor(.textPrimary)
                                .frame(minWidth: 100, alignment: .leading)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                                .background(Color.backgroundSecondary)
                        }
                    }
                    
                    // Data rows
                    ForEach(Array(table.rows.enumerated()), id: \.offset) { index, row in
                        HStack(spacing: 0) {
                            ForEach(Array(row.enumerated()), id: \.offset) { cellIndex, cell in
                                Text(cell)
                                    .bodyMedium()
                                    .foregroundColor(.textPrimary)
                                    .frame(minWidth: 100, alignment: .leading)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 12)
                                    .background(index % 2 == 0 ? Color.backgroundPrimary : Color.backgroundSecondary)
                            }
                        }
                    }
                }
                .background(Color.backgroundSecondary)
                .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

// MARK: - Compact Table

struct CompactTable: View {
    let table: ReportTable
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(table.title)
                .titleSmall()
                .foregroundColor(.textPrimary)
            
            LazyVStack(spacing: 0) {
                ForEach(Array(table.rows.enumerated()), id: \.offset) { index, row in
                    HStack {
                        ForEach(Array(row.enumerated()), id: \.offset) { cellIndex, cell in
                            VStack(alignment: .leading, spacing: 2) {
                                if index == 0 {
                                    Text(table.headers[cellIndex])
                                        .caption()
                                        .foregroundColor(.textSecondary)
                                        .fontWeight(.medium)
                                }
                                Text(cell)
                                    .bodySmall()
                                    .foregroundColor(.textPrimary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(index % 2 == 0 ? Color.backgroundPrimary : Color.backgroundSecondary)
                }
            }
            .background(Color.backgroundSecondary)
            .cornerRadius(8)
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

// MARK: - Summary Cards

struct SummaryCard: View {
    let summary: ReportSummary
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Session Summary")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                SummaryStatCard(
                    title: "Athletes",
                    value: "\(summary.totalAthletes)",
                    icon: "person.2.fill",
                    color: .interactivePrimary
                )
                
                SummaryStatCard(
                    title: "Series",
                    value: "\(summary.totalSeries)",
                    icon: "list.bullet",
                    color: .interactiveSecondary
                )
                
                SummaryStatCard(
                    title: "Repetitions",
                    value: "\(summary.totalReps)",
                    icon: "repeat",
                    color: .success
                )
                
                SummaryStatCard(
                    title: "Consistency",
                    value: String(format: "%.1f%%", summary.consistencyScore * 100),
                    icon: "chart.line.uptrend.xyaxis",
                    color: .warning
                )
            }
            
            VStack(spacing: 8) {
                Text("Pace Statistics")
                    .titleSmall()
                    .foregroundColor(.textPrimary)
                
                HStack {
                    PaceStatView(
                        label: "Average",
                        value: summary.averagePace,
                        color: .textPrimary
                    )
                    
                    Spacer()
                    
                    PaceStatView(
                        label: "Best",
                        value: summary.bestPace,
                        color: .success
                    )
                    
                    Spacer()
                    
                    PaceStatView(
                        label: "Worst",
                        value: summary.worstPace,
                        color: .danger
                    )
                }
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

struct SummaryStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .titleLarge()
                .fontWeight(.bold)
                .foregroundColor(.textPrimary)
            
            Text(title)
                .caption()
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.backgroundPrimary)
        .cornerRadius(8)
    }
}

struct PaceStatView: View {
    let label: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .caption()
                .foregroundColor(.textSecondary)
            
            Text(formatPace(value))
                .bodyMedium()
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
    
    private func formatPace(_ pace: Double) -> String {
        let minutes = Int(pace) / 60
        let seconds = Int(pace) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Table Container

struct TableContainer: View {
    let table: ReportTable
    let isCompact: Bool
    
    init(table: ReportTable, isCompact: Bool = false) {
        self.table = table
        self.isCompact = isCompact
    }
    
    var body: some View {
        if isCompact {
            CompactTable(table: table)
        } else {
            AnalysisTable(table: table)
        }
    }
}

// MARK: - Table Preview

struct TablePreview: View {
    let sampleTable = ReportTable(
        title: "Sample Table",
        headers: ["Athlete", "Time", "Pace", "Δ Target"],
        rows: [
            ["JS", "1:23.45", "1:23", "+0:05"],
            ["SJ", "1:25.12", "1:25", "+0:07"],
            ["MD", "1:22.89", "1:23", "+0:02"]
        ],
        type: .athletePerformance
    )
    
    var body: some View {
        VStack(spacing: 16) {
            AnalysisTable(table: sampleTable)
            
            CompactTable(table: sampleTable)
            
            SummaryCard(summary: ReportSummary(
                totalAthletes: 3,
                totalSeries: 2,
                totalReps: 12,
                averagePace: 83.5,
                bestPace: 78.2,
                worstPace: 89.1,
                consistencyScore: 0.85
            ))
        }
        .padding()
    }
}

#Preview {
    TablePreview()
}
