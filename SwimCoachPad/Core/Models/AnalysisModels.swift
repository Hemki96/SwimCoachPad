import Foundation
import SwiftUI

// MARK: - Analysis Models

struct AnalysisSession: Identifiable, Codable {
    let id: UUID
    let session: Session
    let series: [AnalysisSeries]
    let athletes: [Athlete]
    let poolLength: PoolLength
    let date: Date
    let location: String?
    let notes: String?
    
    init(session: Session, series: [AnalysisSeries], athletes: [Athlete]) {
        self.id = UUID()
        self.session = session
        self.series = series
        self.athletes = athletes
        self.poolLength = session.poolLength
        self.date = session.date
        self.location = session.location
        self.notes = session.notes
    }
}

struct AnalysisSeries: Identifiable, Codable {
    let id: UUID
    let series: Series
    let results: [AnalysisResult]
    let targetPace: TimeInterval?
    let restTime: TimeInterval?
    
    init(series: Series, results: [AnalysisResult]) {
        self.id = UUID()
        self.series = series
        self.results = results
        self.targetPace = series.targetPaceSec.map { TimeInterval($0) }
        self.restTime = series.restSec.map { TimeInterval($0) }
    }
}

struct AnalysisResult: Identifiable, Codable {
    let id: UUID
    let repResult: RepResult
    let athleteReps: [AnalysisAthleteRep]
    let repIndex: Int
    let startTime: Date
    let endTime: Date
    let duration: TimeInterval
    
    init(repResult: RepResult, athleteReps: [AnalysisAthleteRep]) {
        self.id = UUID()
        self.repResult = repResult
        self.athleteReps = athleteReps
        self.repIndex = repResult.repIndex
        self.startTime = repResult.startAt
        self.endTime = repResult.endAt
        self.duration = Double(repResult.durationMs) / 1000.0
    }
}

struct AnalysisAthleteRep: Identifiable, Codable {
    let id: UUID
    let athleteRep: AthleteRep
    let athlete: Athlete
    let time: TimeInterval
    let splits: [TimeInterval]
    let pace: Double
    let targetPaceDelta: Double?
    
    init(athleteRep: AthleteRep, athlete: Athlete, targetPace: TimeInterval?) {
        self.id = UUID()
        self.athleteRep = athleteRep
        self.athlete = athlete
        self.time = Double(athleteRep.timeMs) / 1000.0
        self.splits = athleteRep.splitsMs.map { Double($0) / 1000.0 }
        self.pace = self.splits.isEmpty ? 0 : self.splits.reduce(0, +) / Double(self.splits.count)
        
        if let targetPace = targetPace {
            self.targetPaceDelta = self.pace - targetPace
        } else {
            self.targetPaceDelta = nil
        }
    }
}

// MARK: - Chart Data Models

struct PaceChartData: Identifiable {
    let id = UUID()
    let athlete: Athlete
    let repIndex: Int
    let pace: Double
    let targetPace: Double?
    let date: Date
}

struct SplitVarianceData: Identifiable {
    let id = UUID()
    let athlete: Athlete
    let seriesId: UUID
    let splits: [TimeInterval]
    let mean: Double
    let standardDeviation: Double
    let min: Double
    let max: Double
    let q1: Double
    let q3: Double
}

struct AnalysisHeatmapData: Identifiable {
    let id = UUID()
    let athlete: Athlete
    let repIndex: Int
    let performance: Double // 0.0 to 1.0, where 1.0 is best performance
    let color: Color
}

// MARK: - Export Models

struct ExportConfig: Codable {
    var includeLogo: Bool
    var clubName: String
    var includeDate: Bool
    var includePool: Bool
    var includeNotes: Bool
    var format: ExportFormat
    var encoding: String
    
    init() {
        self.includeLogo = true
        self.clubName = ""
        self.includeDate = true
        self.includePool = true
        self.includeNotes = true
        self.format = .csv
        self.encoding = "UTF-8"
    }
}

enum ExportFormat: String, CaseIterable, Codable {
    case csv = "CSV"
    case json = "JSON"
    case pdf = "PDF"
}

// MARK: - Report Models

struct ReportData: Codable {
    let analysisSession: AnalysisSession
    let tables: [ReportTable]
    let charts: [ReportChart]
    let summary: ReportSummary
}

struct ReportTable: Identifiable, Codable {
    let id: UUID
    let title: String
    let headers: [String]
    let rows: [[String]]
    let type: TableType
    
    init(id: UUID = UUID(), title: String, headers: [String], rows: [[String]], type: TableType) {
        self.id = id
        self.title = title
        self.headers = headers
        self.rows = rows
        self.type = type
    }
}

enum TableType: Codable {
    case sessionOverview
    case seriesDetail
    case athletePerformance
    case splitsAnalysis
}

struct ReportChart: Identifiable, Codable {
    let id: UUID
    let title: String
    let type: ChartType
    private let chartData: ChartDataWrapper
    
    init(id: UUID = UUID(), title: String, type: ChartType, data: Any) {
        self.id = id
        self.title = title
        self.type = type
        self.chartData = ChartDataWrapper(data: data)
    }
    
    var data: Any {
        return chartData.data
    }
}

// Helper struct to handle Any type encoding
private struct ChartDataWrapper: Codable {
    let data: Any
    
    init(data: Any) {
        self.data = data
    }
    
    // Custom encoding - just encode a placeholder since we can't encode Any
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode("Chart data placeholder")
    }
    
    // Custom decoding - just decode a placeholder
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        _ = try container.decode(String.self)
        self.data = "Placeholder"
    }
}

enum ChartType: Codable {
    case paceLine
    case splitBoxplot
    case heatmap
}

struct ReportSummary: Codable {
    let totalAthletes: Int
    let totalSeries: Int
    let totalReps: Int
    let averagePace: Double
    let bestPace: Double
    let worstPace: Double
    let consistencyScore: Double
}

// MARK: - Extensions

extension AnalysisSession {
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    var totalAthletes: Int {
        athletes.count
    }
    
    var totalSeries: Int {
        series.count
    }
    
    var totalReps: Int {
        series.reduce(0) { $0 + $1.results.count }
    }
}

extension AnalysisAthleteRep {
    var formattedTime: String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let milliseconds = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
    
    var formattedPace: String {
        let minutes = Int(pace) / 60
        let seconds = Int(pace) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var formattedTargetPaceDelta: String {
        guard let delta = targetPaceDelta else { return "N/A" }
        let sign = delta >= 0 ? "+" : ""
        let minutes = Int(abs(delta)) / 60
        let seconds = Int(abs(delta)) % 60
        return "\(sign)\(minutes):\(String(format: "%02d", seconds))"
    }
}
