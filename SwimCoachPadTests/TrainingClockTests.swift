import XCTest
@testable import SwimCoachPad

final class TrainingClockTests: XCTestCase {
    
    func testBasicModels() {
        // Test basic model creation
        let series = TrainingSeries(label: "Test Series", repeats: 5, intervalSec: 60, targetPaceSec: 55, restSec: 30)
        XCTAssertEqual(series.label, "Test Series")
        XCTAssertEqual(series.repeats, 5)
        XCTAssertEqual(series.intervalSec, 60)
        XCTAssertEqual(series.targetPaceSec, 55)
        XCTAssertEqual(series.restSec, 30)
        
        let session = TrainingSession(name: "Test Session", series: [series])
        XCTAssertEqual(session.name, "Test Session")
        XCTAssertEqual(session.series.count, 1)
    }
    
    func testTrainingModels() {
        // Test TrainingClock-specific models
        let group = TrainingGroup(name: "Group A", intervalSec: 60, description: "Fast group")
        XCTAssertEqual(group.name, "Group A")
        XCTAssertEqual(group.intervalSec, 60)
        XCTAssertEqual(group.description, "Fast group")
        
        let config = TrainingConfig()
        XCTAssertTrue(config.autoSave)
        XCTAssertTrue(config.audioEnabled)
        XCTAssertTrue(config.hapticEnabled)
        XCTAssertTrue(config.countdownEnabled)
        XCTAssertEqual(config.intervalAdjustment, 5)
    }
    
    func testTrainingState() {
        let idle = TrainingState.idle
        let running = TrainingState.running
        let paused = TrainingState.paused
        let completed = TrainingState.completed
        
        XCTAssertNotEqual(idle, running)
        XCTAssertNotEqual(running, paused)
        XCTAssertNotEqual(paused, completed)
        XCTAssertNotEqual(idle, completed)
    }
    
    func testTimerPhase() {
        let work = TimerPhase.work
        let rest = TimerPhase.rest
        let interval = TimerPhase.interval
        
        XCTAssertNotEqual(work, rest)
        XCTAssertNotEqual(rest, interval)
        XCTAssertNotEqual(work, interval)
    }
    
    func testTimerColor() {
        let green = TimerColor.green
        let yellow = TimerColor.yellow
        let red = TimerColor.red
        
        XCTAssertNotEqual(green, yellow)
        XCTAssertNotEqual(yellow, red)
        XCTAssertNotEqual(green, red)
    }
    
    func testTimerEvent() {
        let start = TimerEvent.TimerEventType.start
        let pause = TimerEvent.TimerEventType.pause
        let resume = TimerEvent.TimerEventType.resume
        let skip = TimerEvent.TimerEventType.skip
        let complete = TimerEvent.TimerEventType.complete
        let intervalStart = TimerEvent.TimerEventType.intervalStart
        let restStart = TimerEvent.TimerEventType.restStart
        let workStart = TimerEvent.TimerEventType.workStart
        let countdown5 = TimerEvent.TimerEventType.countdown5
        let countdown0 = TimerEvent.TimerEventType.countdown0
        
        XCTAssertNotEqual(start, pause)
        XCTAssertNotEqual(pause, resume)
        XCTAssertNotEqual(resume, skip)
        XCTAssertNotEqual(skip, complete)
        XCTAssertNotEqual(complete, intervalStart)
        XCTAssertNotEqual(intervalStart, restStart)
        XCTAssertNotEqual(restStart, workStart)
        XCTAssertNotEqual(workStart, countdown5)
        XCTAssertNotEqual(countdown5, countdown0)
    }
    
    func testTrainingSession() {
        let series1 = TrainingSeries(label: "Warm-up", repeats: 4, intervalSec: 120, order: 1)
        let series2 = TrainingSeries(label: "Main Set", repeats: 8, intervalSec: 90, targetPaceSec: 60, order: 2)
        let series3 = TrainingSeries(label: "Cool-down", repeats: 2, intervalSec: 180, order: 3)
        
        let group1 = TrainingGroup(name: "Group A", intervalSec: 60, description: "Fast group")
        let group2 = TrainingGroup(name: "Group B", intervalSec: 75, description: "Slow group")
        
        let session = TrainingSession(
            name: "Multi-Group Training",
            series: [series1, series2, series3],
            groups: [group1, group2]
        )
        
        XCTAssertEqual(session.name, "Multi-Group Training")
        XCTAssertEqual(session.series.count, 3)
        XCTAssertEqual(session.groups.count, 2)
        XCTAssertFalse(session.isActive)
        XCTAssertNil(session.startTime)
        XCTAssertNil(session.pauseTime)
        XCTAssertEqual(session.totalPausedTime, 0)
        XCTAssertEqual(session.currentSeriesIndex, 0)
        XCTAssertEqual(session.currentRepeatIndex, 0)
        XCTAssertEqual(session.currentGroupIndex, 0)
    }
    
    func testTrainingSeries() {
        let series = TrainingSeries(
            label: "Test Series",
            repeats: 10,
            intervalSec: 90,
            targetPaceSec: 65,
            restSec: 30,
            order: 1
        )
        
        XCTAssertEqual(series.label, "Test Series")
        XCTAssertEqual(series.repeats, 10)
        XCTAssertEqual(series.intervalSec, 90)
        XCTAssertEqual(series.targetPaceSec, 65)
        XCTAssertEqual(series.restSec, 30)
        XCTAssertEqual(series.order, 1)
    }
    
    func testTrainingGroup() {
        let group = TrainingGroup(
            name: "Test Group",
            intervalSec: 75,
            description: "Test description"
        )
        
        XCTAssertEqual(group.name, "Test Group")
        XCTAssertEqual(group.intervalSec, 75)
        XCTAssertEqual(group.description, "Test description")
        XCTAssertFalse(group.isActive)
        XCTAssertNil(group.startTime)
        XCTAssertNil(group.pauseTime)
        XCTAssertEqual(group.totalPausedTime, 0)
    }
}
