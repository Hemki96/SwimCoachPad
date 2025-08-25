import XCTest
@testable import SwimCoachPad

final class AnalysisSnapshotTests: XCTestCase {
    
    func testBasicAnalysisModels() throws {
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
        XCTAssertEqual(series.order, 1)
    }
    
    func testExportConfig() throws {
        var config = ExportConfig()
        
        // Test format changes
        config.format = .csv
        XCTAssertEqual(config.format, .csv)
        
        config.format = .json
        XCTAssertEqual(config.format, .json)
        
        config.format = .pdf
        XCTAssertEqual(config.format, .pdf)
    }
    
    func testAnalysisModels() throws {
        // Test AnalysisModels
        let table = ReportTable(
            title: "Test Table", 
            headers: ["A", "B"], 
            rows: [["1", "2"], ["3", "4"]], 
            type: .sessionOverview
        )
        XCTAssertEqual(table.title, "Test Table")
        XCTAssertEqual(table.headers.count, 2)
        XCTAssertEqual(table.rows.count, 2)
        XCTAssertEqual(table.type, .sessionOverview)
        
        let chart = ReportChart(
            title: "Test Chart", 
            type: .paceLine, 
            data: [1.0, 2.0, 3.0]
        )
        XCTAssertEqual(chart.title, "Test Chart")
        XCTAssertEqual(chart.type, .paceLine)
    }
}
