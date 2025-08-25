import SwiftUI
import Charts

// MARK: - Pace Line Chart

struct PaceLineChart: View {
    let data: [PaceChartData]
    let title: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            if #available(iOS 16.0, *) {
                Chart(data) { item in
                    LineMark(
                        x: .value("Repetition", item.repIndex + 1),
                        y: .value("Pace", item.pace)
                    )
                    .foregroundStyle(by: .value("Athlete", item.athlete.code))
                    
                    if let targetPace = item.targetPace {
                        RuleMark(y: .value("Target", targetPace))
                            .foregroundStyle(.orange)
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisGridLine()
                        AxisValueLabel()
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisGridLine()
                        AxisValueLabel(format: FloatingPointFormatStyle<Double>.number.precision(.fractionLength(1)))
                    }
                }
                .frame(height: 200)
            } else {
                LegacyPaceLineChart(data: data, title: title)
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

struct LegacyPaceLineChart: View {
    let data: [PaceChartData]
    let title: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            Text("Charts require iOS 16+")
                .bodyMedium()
                .foregroundColor(.textSecondary)
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

// MARK: - Split Variance Boxplot

struct SplitVarianceBoxplot: View {
    let data: [SplitVarianceData]
    let title: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            if #available(iOS 16.0, *) {
                Chart(data) { item in
                    BarMark(
                        x: .value("Athlete", item.athlete.code),
                        y: .value("Median", item.mean)
                    )
                    .foregroundStyle(.blue)
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisGridLine()
                        AxisValueLabel()
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisGridLine()
                        AxisValueLabel(format: FloatingPointFormatStyle<Double>.number.precision(.fractionLength(2)))
                    }
                }
                .frame(height: 200)
            } else {
                LegacyBoxplot(data: data, title: title)
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

struct LegacyBoxplot: View {
    let data: [SplitVarianceData]
    let title: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            Text("Charts require iOS 16+")
                .bodyMedium()
                .foregroundColor(.textSecondary)
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

// MARK: - Performance Heatmap

struct PerformanceHeatmap: View {
    let data: [AnalysisHeatmapData]
    let title: String
    
    private var groupedData: [String: [AnalysisHeatmapData]] {
        Dictionary(grouping: data) { $0.athlete.code }
    }
    
    private var maxRepIndex: Int {
        data.map { $0.repIndex }.max() ?? 0
    }
    
    private var repIndices: [Int] {
        Array(0...maxRepIndex)
    }
    
    private var athleteCodes: [String] {
        Array(groupedData.keys.sorted())
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            ScrollView([.horizontal, .vertical], showsIndicators: false) {
                VStack(alignment: .leading, spacing: 8) {
                    // Header row
                    HStack(spacing: 4) {
                        Text("Athlete")
                            .caption()
                            .foregroundColor(.textSecondary)
                            .frame(width: 60, alignment: .leading)
                        
                        LazyHStack(spacing: 4) {
                            ForEach(repIndices, id: \.self) { repIndex in
                                Text("\(repIndex + 1)")
                                    .caption()
                                    .foregroundColor(.textSecondary)
                                    .frame(width: 30)
                            }
                        }
                    }
                    
                    // Data rows
                    LazyVStack(spacing: 4) {
                        ForEach(athleteCodes, id: \.self) { athleteCode in
                            HeatmapRow(
                                athleteCode: athleteCode,
                                repIndices: repIndices,
                                data: groupedData[athleteCode] ?? []
                            )
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

struct HeatmapRow: View {
    let athleteCode: String
    let repIndices: [Int]
    let data: [AnalysisHeatmapData]
    
    var body: some View {
        HStack(spacing: 4) {
            Text(athleteCode)
                .caption()
                .foregroundColor(.textPrimary)
                .frame(width: 60, alignment: .leading)
            
            LazyHStack(spacing: 4) {
                ForEach(repIndices, id: \.self) { repIndex in
                    HeatmapCell(
                        repIndex: repIndex,
                        data: data
                    )
                }
            }
        }
    }
}

struct HeatmapCell: View {
    let repIndex: Int
    let data: [AnalysisHeatmapData]
    
    private var heatmapItem: AnalysisHeatmapData? {
        data.first { $0.repIndex == repIndex }
    }
    
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(heatmapItem?.color ?? Color.backgroundSecondary)
            .frame(width: 30, height: 30)
            .overlay(
                Text(String(format: "%.1f", heatmapItem?.performance ?? 0))
                    .caption()
                    .foregroundColor(Color.white)
                    .fontWeight(.bold)
            )
    }
}

// MARK: - Chart Container

struct ChartContainer: View {
    let chart: ReportChart
    
    var body: some View {
        switch chart.type {
        case .paceLine:
            if let data = chart.data as? [PaceChartData] {
                PaceLineChart(data: data, title: chart.title)
            } else {
                ChartErrorView(title: chart.title)
            }
        case .splitBoxplot:
            if let data = chart.data as? [SplitVarianceData] {
                SplitVarianceBoxplot(data: data, title: chart.title)
            } else {
                ChartErrorView(title: chart.title)
            }
        case .heatmap:
            if let data = chart.data as? [AnalysisHeatmapData] {
                PerformanceHeatmap(data: data, title: chart.title)
            } else {
                ChartErrorView(title: chart.title)
            }
        }
    }
}

struct ChartErrorView: View {
    let title: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title)
                .foregroundColor(.orange)
            
            Text("Chart Error")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            Text("Unable to display \(title)")
                .bodyMedium()
                .foregroundColor(.textSecondary)
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
    }
}

// MARK: - Chart Preview

struct ChartPreview: View {
    let data: [PaceChartData]
    
    var body: some View {
        VStack(spacing: 16) {
            PaceLineChart(data: data, title: "Sample Pace Chart")
            
            let varianceData = [
                SplitVarianceData(
                    athlete: Athlete(name: "Test", code: "T1"),
                    seriesId: UUID(),
                    splits: [1.2, 1.3, 1.1, 1.4, 1.2],
                    mean: 1.24,
                    standardDeviation: 0.12,
                    min: 1.1,
                    max: 1.4,
                    q1: 1.15,
                    q3: 1.35
                )
            ]
            
            SplitVarianceBoxplot(data: varianceData, title: "Sample Variance Chart")
            
            let heatmapData = [
                AnalysisHeatmapData(
                    athlete: Athlete(name: "Test", code: "T1"),
                    repIndex: 0,
                    performance: 0.8,
                    color: .success
                ),
                AnalysisHeatmapData(
                    athlete: Athlete(name: "Test", code: "T1"),
                    repIndex: 1,
                    performance: 0.6,
                    color: .warning
                )
            ]
            PerformanceHeatmap(data: heatmapData, title: "Sample Heatmap")
        }
    }
}

#Preview {
    ChartPreview(data: [
        PaceChartData(
            athlete: Athlete(name: "Test", code: "T1"),
            repIndex: 0,
            pace: 1.2,
            targetPace: 1.3,
            date: Date()
        ),
        PaceChartData(
            athlete: Athlete(name: "Test", code: "T1"),
            repIndex: 1,
            pace: 1.1,
            targetPace: 1.3,
            date: Date()
        )
    ])
}
