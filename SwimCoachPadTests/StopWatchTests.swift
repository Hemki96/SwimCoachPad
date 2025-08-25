import XCTest
@testable import SwimCoachPad

final class StopWatchTests: XCTestCase {
    
    func testBasicModels() {
        // Test basic model creation
        let athlete = Athlete(name: "Test Athlete", code: "TA")
        XCTAssertEqual(athlete.name, "Test Athlete")
        XCTAssertEqual(athlete.code, "TA")
        
        let session = Session(date: Date(), location: "Test Pool", poolLength: .short)
        XCTAssertEqual(session.poolLength, .short)
        XCTAssertEqual(session.location, "Test Pool")
    }
    
    func testStopWatchModels() {
        // Test StopWatch-specific models
        let config = StopWatchConfig()
        XCTAssertTrue(config.hapticEnabled)
        XCTAssertTrue(config.enableHapticFeedback)
        XCTAssertTrue(config.enableAudioFeedback)
        XCTAssertEqual(config.maxAthletesPerRow, 4)
        XCTAssertEqual(config.defaultSplitDistance, .fifty)
        XCTAssertEqual(config.undoTimeout, 10.0)
        XCTAssertTrue(config.autoAssignToCurrentRepeat)
        
        // Test new configuration options
        XCTAssertEqual(config.timerPrecision, 0.01)
        XCTAssertTrue(config.showDeltaToTarget)
        XCTAssertTrue(config.colorCodeDeltas)
        XCTAssertTrue(config.confirmDeletions)
        XCTAssertTrue(config.validateSplitSums)
        XCTAssertEqual(config.splitTolerance, 0.05)
        XCTAssertTrue(config.startStopBeeps)
        XCTAssertTrue(config.splitBeeps)
        XCTAssertTrue(config.autoSaveSessions)
        XCTAssertEqual(config.autoSaveInterval, 30.0)
        XCTAssertTrue(config.backgroundTimer)
        XCTAssertFalse(config.optimizeForLargeGroups)
        XCTAssertTrue(config.calculateVariance)
        XCTAssertTrue(config.detectNegativeSplits)
        XCTAssertTrue(config.generateHeatmaps)
        XCTAssertEqual(config.heatmapThresholds, .standard)
        XCTAssertTrue(config.voiceOverAnnouncements)
        XCTAssertTrue(config.largeHitTargets)
        XCTAssertFalse(config.highContrastMode)
        XCTAssertFalse(config.reduceMotion)
    }
    
    func testHeatmapThresholds() {
        let conservative = HeatmapThresholds.conservative
        let standard = HeatmapThresholds.standard
        let aggressive = HeatmapThresholds.aggressive
        
        XCTAssertNotEqual(conservative, standard)
        XCTAssertNotEqual(standard, aggressive)
        XCTAssertNotEqual(conservative, aggressive)
        
        let allCases = HeatmapThresholds.allCases
        XCTAssertEqual(allCases.count, 3)
        XCTAssertTrue(allCases.contains(conservative))
        XCTAssertTrue(allCases.contains(standard))
        XCTAssertTrue(allCases.contains(aggressive))
    }
    
    func testSplitDistance() {
        let twentyFive = SplitDistance.twentyFive
        let fifty = SplitDistance.fifty
        let hundred = SplitDistance.hundred
        
        XCTAssertEqual(twentyFive.rawValue, 25)
        XCTAssertEqual(fifty.rawValue, 50)
        XCTAssertEqual(hundred.rawValue, 100)
        
        XCTAssertEqual(twentyFive.displayName, "25m")
        XCTAssertEqual(fifty.displayName, "50m")
        XCTAssertEqual(hundred.displayName, "100m")
        
        XCTAssertEqual(twentyFive.paceMultiplier, 4.0)
        XCTAssertEqual(fifty.paceMultiplier, 2.0)
        XCTAssertEqual(hundred.paceMultiplier, 1.0)
        
        let allCases = SplitDistance.allCases
        XCTAssertEqual(allCases.count, 3)
    }
    
    func testStopWatchState() {
        let state = StopWatchState()
        XCTAssertFalse(state.isRunning)
        XCTAssertNil(state.startTime)
        XCTAssertEqual(state.currentTime, 0)
        XCTAssertEqual(state.lastSplitTime, 0)
        XCTAssertNil(state.selectedAthleteId)
        XCTAssertTrue(state.undoStack.isEmpty)
        XCTAssertFalse(state.errorCorrectionMode)
        XCTAssertEqual(state.currentRepeatIndex, 0)
        XCTAssertFalse(state.canUndo)
    }
}
