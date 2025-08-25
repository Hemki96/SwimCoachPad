import Foundation
import Combine
import SwiftUI

@MainActor
class AnalysisManager: ObservableObject {
    @Published var selectedSession: Session?
    @Published var analysisSession: AnalysisSession?
    @Published var reportData: ReportData?
    @Published var exportConfig = ExportConfig()
    @Published var isLoading = false
    @Published var errorState: ErrorState?
    
    struct ErrorState {
        let message: String
        let code: String
        let timestamp: Date
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Data Loading
    
    func loadAnalysisData(for session: Session) async {
        isLoading = true
        errorState = nil
        
        do {
            let analysisSession = try await createAnalysisSession(from: session)
            self.analysisSession = analysisSession
            self.reportData = try await generateReportData(from: analysisSession)
        } catch {
            errorState = ErrorState(
                message: "Failed to load analysis data: \(error.localizedDescription)",
                code: "ANALYSIS_LOAD_ERROR",
                timestamp: Date()
            )
        }
        
        isLoading = false
    }
    
    private func createAnalysisSession(from session: Session) async throws -> AnalysisSession {
        // This would typically load from Core Data repositories
        // For now, we'll create mock data
        let athletes = [
            Athlete(name: "John Smith", code: "JS", laneGroup: "A", year: 2005),
            Athlete(name: "Sarah Johnson", code: "SJ", laneGroup: "A", year: 2006),
            Athlete(name: "Mike Davis", code: "MD", laneGroup: "B", year: 2004)
        ]
        
        let series = [
            Series(sessionId: session.id, label: "Warm-up", repeats: 4, intervalSec: 60, targetPaceSec: 30, restSec: 30, groupId: "A", order: 1),
            Series(sessionId: session.id, label: "Main Set", repeats: 8, intervalSec: 90, targetPaceSec: 25, restSec: 45, groupId: "A", order: 2)
        ]
        
        let analysisSeries = series.map { series in
            createMockAnalysisSeries(from: series, athletes: athletes)
        }
        
        return AnalysisSession(session: session, series: analysisSeries, athletes: athletes)
    }
    
    private func createMockAnalysisSeries(from series: Series, athletes: [Athlete]) -> AnalysisSeries {
        let results = (0..<series.repeats).map { repIndex in
            createMockAnalysisResult(repIndex: repIndex, athletes: athletes, targetPace: series.targetPaceSec.map { TimeInterval($0) })
        }
        
        return AnalysisSeries(series: series, results: results)
    }
    
    private func createMockAnalysisResult(repIndex: Int, athletes: [Athlete], targetPace: TimeInterval?) -> AnalysisResult {
        let startTime = Date().addingTimeInterval(TimeInterval(repIndex * 60))
        let endTime = startTime.addingTimeInterval(30 + Double.random(in: -5...5))
        
        let repResult = RepResult(
            seriesId: UUID(),
            repIndex: repIndex,
            startAt: startTime,
            endAt: endTime,
            durationMs: Int((endTime.timeIntervalSince(startTime)) * 1000)
        )
        
        let athleteReps = athletes.map { athlete in
            let time = 30 + Double.random(in: -3...3)
            let splits = [time * 0.4, time * 0.6]
            let athleteRep = AthleteRep(
                repResultId: repResult.id,
                athleteId: athlete.id,
                timeMs: Int(time * 1000),
                splitsMs: splits.map { Int($0 * 1000) }
            )
            
            return AnalysisAthleteRep(athleteRep: athleteRep, athlete: athlete, targetPace: targetPace)
        }
        
        return AnalysisResult(repResult: repResult, athleteReps: athleteReps)
    }
    
    // MARK: - Report Generation
    
    private func generateReportData(from analysisSession: AnalysisSession) async throws -> ReportData {
        let tables = generateTables(from: analysisSession)
        let charts = generateCharts(from: analysisSession)
        let summary = generateSummary(from: analysisSession)
        
        return ReportData(
            analysisSession: analysisSession,
            tables: tables,
            charts: charts,
            summary: summary
        )
    }
    
    private func generateTables(from analysisSession: AnalysisSession) -> [ReportTable] {
        var tables: [ReportTable] = []
        
        // Session Overview Table
        tables.append(createSessionOverviewTable(from: analysisSession))
        
        // Series Detail Tables
        for series in analysisSession.series {
            tables.append(createSeriesDetailTable(from: series))
        }
        
        // Athlete Performance Table
        tables.append(createAthletePerformanceTable(from: analysisSession))
        
        // Splits Analysis Table
        tables.append(createSplitsAnalysisTable(from: analysisSession))
        
        return tables
    }
    
    private func createSessionOverviewTable(from analysisSession: AnalysisSession) -> ReportTable {
        let headers = ["Metric", "Value"]
        let rows = [
            ["Date", analysisSession.formattedDate],
            ["Location", analysisSession.location ?? "N/A"],
            ["Pool Length", "\(analysisSession.poolLength.rawValue)m"],
            ["Total Athletes", "\(analysisSession.totalAthletes)"],
            ["Total Series", "\(analysisSession.totalSeries)"],
            ["Total Repetitions", "\(analysisSession.totalReps)"]
        ]
        
        return ReportTable(title: "Session Overview", headers: headers, rows: rows, type: .sessionOverview)
    }
    
    private func createSeriesDetailTable(from series: AnalysisSeries) -> ReportTable {
        let headers = ["Athlete", "Rep", "Time", "Pace", "Δ Target", "Splits"]
        let rows = series.results.flatMap { result in
            result.athleteReps.map { athleteRep in
                [
                    athleteRep.athlete.code,
                    "\(result.repIndex + 1)",
                    athleteRep.formattedTime,
                    athleteRep.formattedPace,
                    athleteRep.formattedTargetPaceDelta,
                    athleteRep.splits.map { String(format: "%.1f", $0) }.joined(separator: ", ")
                ]
            }
        }
        
        return ReportTable(title: "\(series.series.label) - Details", headers: headers, rows: rows, type: .seriesDetail)
    }
    
    private func createAthletePerformanceTable(from analysisSession: AnalysisSession) -> ReportTable {
        let headers = ["Athlete", "Avg Time", "Best Time", "Worst Time", "Consistency", "Total Reps"]
        let rows = analysisSession.athletes.map { athlete in
            let athleteReps = analysisSession.series.flatMap { $0.results }.flatMap { $0.athleteReps }.filter { $0.athlete.id == athlete.id }
            let times = athleteReps.map { $0.time }
            let avgTime = times.isEmpty ? 0 : times.reduce(0, +) / Double(times.count)
            let bestTime = times.min() ?? 0
            let worstTime = times.max() ?? 0
            let consistency = calculateConsistency(times: times)
            
            return [
                athlete.code,
                String(format: "%.1f", avgTime),
                String(format: "%.1f", bestTime),
                String(format: "%.1f", worstTime),
                String(format: "%.1f%%", consistency * 100),
                "\(athleteReps.count)"
            ]
        }
        
        return ReportTable(title: "Athlete Performance", headers: headers, rows: rows, type: .athletePerformance)
    }
    
    private func createSplitsAnalysisTable(from analysisSession: AnalysisSession) -> ReportTable {
        let headers = ["Athlete", "Split", "Avg Time", "Std Dev", "Min", "Max"]
        let rows = analysisSession.athletes.flatMap { athlete in
            let athleteReps = analysisSession.series.flatMap { $0.results }.flatMap { $0.athleteReps }.filter { $0.athlete.id == athlete.id }
            
            return athleteReps.enumerated().map { index, athleteRep in
                let splits = athleteRep.splits
                let avgSplit = splits.isEmpty ? 0 : splits.reduce(0, +) / Double(splits.count)
                let stdDev = calculateStandardDeviation(values: splits)
                let minSplit = splits.min() ?? 0
                let maxSplit = splits.max() ?? 0
                
                return [
                    athlete.code,
                    "Split \(index + 1)",
                    String(format: "%.1f", avgSplit),
                    String(format: "%.1f", stdDev),
                    String(format: "%.1f", minSplit),
                    String(format: "%.1f", maxSplit)
                ]
            }
        }
        
        return ReportTable(title: "Splits Analysis", headers: headers, rows: rows, type: .splitsAnalysis)
    }
    
    private func generateCharts(from analysisSession: AnalysisSession) -> [ReportChart] {
        var charts: [ReportChart] = []
        
        // Pace Line Chart
        let paceData = generatePaceChartData(from: analysisSession)
        charts.append(ReportChart(title: "Pace Progression", type: .paceLine, data: paceData))
        
        // Split Variance Boxplot
        let varianceData = generateSplitVarianceData(from: analysisSession)
        charts.append(ReportChart(title: "Split Variance", type: .splitBoxplot, data: varianceData))
        
        // Heatmap
        let heatmapData = generateHeatmapData(from: analysisSession)
        charts.append(ReportChart(title: "Performance Heatmap", type: .heatmap, data: heatmapData))
        
        return charts
    }
    
    private func generatePaceChartData(from analysisSession: AnalysisSession) -> [PaceChartData] {
        return analysisSession.series.flatMap { series in
            series.results.flatMap { result in
                result.athleteReps.map { athleteRep in
                    PaceChartData(
                        athlete: athleteRep.athlete,
                        repIndex: result.repIndex,
                        pace: athleteRep.pace,
                        targetPace: series.targetPace,
                        date: result.startTime
                    )
                }
            }
        }
    }
    
    private func generateSplitVarianceData(from analysisSession: AnalysisSession) -> [SplitVarianceData] {
        return analysisSession.athletes.map { athlete in
            let athleteReps = analysisSession.series.flatMap { $0.results }.flatMap { $0.athleteReps }.filter { $0.athlete.id == athlete.id }
            let allSplits = athleteReps.flatMap { $0.splits }
            
            let mean = allSplits.isEmpty ? 0 : allSplits.reduce(0, +) / Double(allSplits.count)
            let stdDev = calculateStandardDeviation(values: allSplits)
            let sortedSplits = allSplits.sorted()
            let min = sortedSplits.first ?? 0
            let max = sortedSplits.last ?? 0
            let q1 = sortedSplits.isEmpty ? 0 : sortedSplits[sortedSplits.count / 4]
            let q3 = sortedSplits.isEmpty ? 0 : sortedSplits[sortedSplits.count * 3 / 4]
            
            return SplitVarianceData(
                athlete: athlete,
                seriesId: UUID(),
                splits: allSplits,
                mean: mean,
                standardDeviation: stdDev,
                min: min,
                max: max,
                q1: q1,
                q3: q3
            )
        }
    }
    
    private func generateHeatmapData(from analysisSession: AnalysisSession) -> [AnalysisHeatmapData] {
        return analysisSession.series.flatMap { series in
            series.results.flatMap { result in
                result.athleteReps.map { athleteRep in
                    let performance = calculatePerformanceScore(athleteRep: athleteRep, targetPace: series.targetPace)
                    let color = performanceColor(performance: performance)
                    
                    return AnalysisHeatmapData(
                        athlete: athleteRep.athlete,
                        repIndex: result.repIndex,
                        performance: performance,
                        color: color
                    )
                }
            }
        }
    }
    
    private func generateSummary(from analysisSession: AnalysisSession) -> ReportSummary {
        let allAthleteReps = analysisSession.series.flatMap { $0.results }.flatMap { $0.athleteReps }
        let allPaces = allAthleteReps.map { $0.pace }.filter { $0 > 0 }
        
        let averagePace = allPaces.isEmpty ? 0 : allPaces.reduce(0, +) / Double(allPaces.count)
        let bestPace = allPaces.min() ?? 0
        let worstPace = allPaces.max() ?? 0
        let consistencyScore = calculateConsistency(times: allPaces)
        
        return ReportSummary(
            totalAthletes: analysisSession.totalAthletes,
            totalSeries: analysisSession.totalSeries,
            totalReps: analysisSession.totalReps,
            averagePace: averagePace,
            bestPace: bestPace,
            worstPace: worstPace,
            consistencyScore: consistencyScore
        )
    }
    
    // MARK: - Export Functions
    
    func exportReport() async throws -> URL {
        guard let reportData = reportData else {
            throw AnalysisError.noDataAvailable
        }
        
        switch exportConfig.format {
        case .csv:
            return try await exportToCSV(reportData: reportData)
        case .json:
            return try await exportToJSON(reportData: reportData)
        case .pdf:
            return try await exportToPDF(reportData: reportData)
        }
    }
    
    private func exportToCSV(reportData: ReportData) async throws -> URL {
        var csvContent = "SwimCoachPad Analysis Report\n"
        csvContent += "Date: \(reportData.analysisSession.formattedDate)\n"
        csvContent += "Location: \(reportData.analysisSession.location ?? "N/A")\n\n"
        
        for table in reportData.tables {
            csvContent += "\(table.title)\n"
            csvContent += table.headers.joined(separator: ",") + "\n"
            for row in table.rows {
                csvContent += row.joined(separator: ",") + "\n"
            }
            csvContent += "\n"
        }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "swim_analysis_\(Date().timeIntervalSince1970).csv"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        try csvContent.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
    
    private func exportToJSON(reportData: ReportData) async throws -> URL {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let jsonData = try encoder.encode(reportData)
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "swim_analysis_\(Date().timeIntervalSince1970).json"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        try jsonData.write(to: fileURL)
        return fileURL
    }
    
    private func exportToPDF(reportData: ReportData) async throws -> URL {
        // This would generate a PDF using PDFKit or similar
        // For now, we'll create a simple text file as placeholder
        var pdfContent = "SwimCoachPad Analysis Report\n"
        pdfContent += "Generated: \(Date())\n\n"
        
        for table in reportData.tables {
            pdfContent += "\(table.title)\n"
            pdfContent += String(repeating: "=", count: table.title.count) + "\n\n"
            for row in table.rows {
                pdfContent += row.joined(separator: " | ") + "\n"
            }
            pdfContent += "\n"
        }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "swim_analysis_\(Date().timeIntervalSince1970).pdf"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        try pdfContent.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
    
    // MARK: - Helper Functions
    
    private func calculateStandardDeviation(values: [Double]) -> Double {
        guard values.count > 1 else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDifferences = values.map { pow($0 - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(values.count)
        return sqrt(variance)
    }
    
    private func calculateConsistency(times: [Double]) -> Double {
        guard times.count > 1 else { return 1.0 }
        let stdDev = calculateStandardDeviation(values: times)
        let mean = times.reduce(0, +) / Double(times.count)
        let coefficientOfVariation = stdDev / mean
        return max(0, 1 - coefficientOfVariation)
    }
    
    private func calculatePerformanceScore(athleteRep: AnalysisAthleteRep, targetPace: TimeInterval?) -> Double {
        guard let targetPace = targetPace else { return 0.5 }
        let paceDifference = abs(athleteRep.pace - targetPace)
        let maxDifference = targetPace * 0.5 // 50% tolerance
        return max(0, 1 - (paceDifference / maxDifference))
    }
    
    private func performanceColor(performance: Double) -> Color {
        switch performance {
        case 0.8...1.0:
            return .success
        case 0.6..<0.8:
            return .warning
        default:
            return .danger
        }
    }
}

// MARK: - Errors

enum AnalysisError: LocalizedError {
    case noDataAvailable
    case exportFailed
    
    var errorDescription: String? {
        switch self {
        case .noDataAvailable:
            return "No analysis data available"
        case .exportFailed:
            return "Failed to export report"
        }
    }
}
