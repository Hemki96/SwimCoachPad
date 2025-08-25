import XCTest
@testable import SwimCoachPad

final class AnalysisTests: XCTestCase {
    
    func testBasicModels() {
        // Test basic model creation
        let athlete = Athlete(name: "Test Athlete", code: "TA")
        XCTAssertEqual(athlete.name, "Test Athlete")
        XCTAssertEqual(athlete.code, "TA")
        
        let session = Session(date: Date(), location: "Test Pool", poolLength: .short)
        XCTAssertEqual(session.poolLength, .short)
        XCTAssertEqual(session.location, "Test Pool")
        
        let series = Series(sessionId: session.id, label: "Test Series", repeats: 5, intervalSec: 60, order: 1)
        XCTAssertEqual(series.repeats, 5)
        XCTAssertEqual(series.intervalSec, 60)
    }
    
    func testAnalysisModels() {
        // Test Analysis-specific models
        let table = ReportTable(
            title: "Test Table",
            headers: ["Athlete", "Time", "Pace"],
            rows: [["John", "60.5", "60.5s/100m"]],
            type: .sessionOverview
        )
        
        XCTAssertEqual(table.title, "Test Table")
        XCTAssertEqual(table.headers.count, 3)
        XCTAssertEqual(table.rows.count, 1)
        XCTAssertEqual(table.type, .sessionOverview)
        
        let chart = ReportChart(
            title: "Test Chart",
            type: .paceLine,
            data: []
        )
        
        XCTAssertEqual(chart.title, "Test Chart")
        XCTAssertEqual(chart.type, .paceLine)
        // Note: chart.data is Any type, so we can't easily test it
    }
    
    func testExportConfig() {
        let config = ExportConfig()
        XCTAssertEqual(config.format, .csv)
        XCTAssertTrue(config.includeLogo)
        XCTAssertTrue(config.includeDate)
        XCTAssertTrue(config.includePool)
        XCTAssertTrue(config.includeNotes)
        XCTAssertEqual(config.encoding, "UTF-8")
    }
    
    func testTableType() {
        let sessionOverview = TableType.sessionOverview
        let seriesDetail = TableType.seriesDetail
        let athletePerformance = TableType.athletePerformance
        let splitsAnalysis = TableType.splitsAnalysis
        
        // Test that they are different cases
        XCTAssertNotEqual(sessionOverview, seriesDetail)
        XCTAssertNotEqual(seriesDetail, athletePerformance)
        XCTAssertNotEqual(athletePerformance, splitsAnalysis)
    }
    
    func testChartType() {
        let paceLine = ChartType.paceLine
        let splitBoxplot = ChartType.splitBoxplot
        let heatmap = ChartType.heatmap
        
        XCTAssertNotEqual(paceLine, splitBoxplot)
        XCTAssertNotEqual(splitBoxplot, heatmap)
        XCTAssertNotEqual(paceLine, heatmap)
    }
    
    func testExportFormat() {
        let pdf = ExportFormat.pdf
        let csv = ExportFormat.csv
        let json = ExportFormat.json
        
        XCTAssertNotEqual(pdf, csv)
        XCTAssertNotEqual(csv, json)
        XCTAssertNotEqual(pdf, json)
    }
    
    func testPaceChartData() {
        let athlete = Athlete(name: "John Doe", code: "JD")
        let data = PaceChartData(
            athlete: athlete,
            repIndex: 1,
            pace: 60.5,
            targetPace: 60.0,
            date: Date()
        )
        
        XCTAssertEqual(data.athlete.name, "John Doe")
        XCTAssertEqual(data.repIndex, 1)
        XCTAssertEqual(data.pace, 60.5)
        XCTAssertEqual(data.targetPace, 60.0)
    }
    
    func testSplitVarianceData() {
        let athlete = Athlete(name: "Jane Smith", code: "JS")
        let data = SplitVarianceData(
            athlete: athlete,
            seriesId: UUID(),
            splits: [30.0, 31.0, 29.5, 30.5],
            mean: 30.25,
            standardDeviation: 0.5,
            min: 29.5,
            max: 31.0,
            q1: 29.75,
            q3: 30.75
        )
        
        XCTAssertEqual(data.athlete.name, "Jane Smith")
        XCTAssertEqual(data.splits.count, 4)
        XCTAssertEqual(data.mean, 30.25)
        XCTAssertEqual(data.standardDeviation, 0.5)
        XCTAssertEqual(data.min, 29.5)
        XCTAssertEqual(data.max, 31.0)
    }
    
    func testAnalysisHeatmapData() {
        let athlete = Athlete(name: "Bob Johnson", code: "BJ")
        let data = AnalysisHeatmapData(
            athlete: athlete,
            repIndex: 2,
            performance: 0.8,
            color: .green
        )
        
        XCTAssertEqual(data.athlete.name, "Bob Johnson")
        XCTAssertEqual(data.repIndex, 2)
        XCTAssertEqual(data.performance, 0.8)
        XCTAssertEqual(data.color, .green)
    }
}
