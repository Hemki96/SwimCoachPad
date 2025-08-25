import XCTest
@testable import SwimCoachPad

final class MeetModeTests: XCTestCase {
    
    func testBasicModels() {
        // Test basic model creation
        let meet = MeetModeMeet(name: "Test Meet", poolLength: .short)
        XCTAssertEqual(meet.name, "Test Meet")
        XCTAssertEqual(meet.poolLength, .short)
        
        let event = MeetEvent(name: "100m Freestyle", distance: 100, stroke: .freestyle)
        XCTAssertEqual(event.name, "100m Freestyle")
        XCTAssertEqual(event.distance, 100)
        XCTAssertEqual(event.stroke, .freestyle)
        
        let athlete = MeetAthlete(name: "John Doe", code: "JD")
        XCTAssertEqual(athlete.name, "John Doe")
        XCTAssertEqual(athlete.code, "JD")
    }
    
    func testMeetModeModels() {
        // Test MeetMode-specific models
        let meet = MeetModeMeet(
            name: "Test Meet",
            location: "Test Pool",
            poolLength: .short
        )
        
        XCTAssertEqual(meet.name, "Test Meet")
        XCTAssertEqual(meet.poolLength, .short)
        XCTAssertEqual(meet.location, "Test Pool")
        XCTAssertTrue(meet.events.isEmpty)
        
        let state = MeetModeState()
        XCTAssertFalse(state.isTiming)
        XCTAssertNil(state.currentMeet)
        XCTAssertNil(state.currentEvent)
        XCTAssertNil(state.currentHeat)
        XCTAssertNil(state.selectedLaneId)
        XCTAssertEqual(state.currentTime, 0)
        XCTAssertNil(state.raceStartTime)
        XCTAssertNil(state.raceEndTime)
    }
    
    func testMeetEvent() {
        let event = MeetEvent(
            name: "200m Butterfly",
            distance: 200,
            stroke: .butterfly
        )
        
        XCTAssertEqual(event.name, "200m Butterfly")
        XCTAssertEqual(event.distance, 200)
        XCTAssertEqual(event.stroke, .butterfly)
        XCTAssertTrue(event.heats.isEmpty)
    }
    
    func testMeetHeat() {
        let heat = MeetHeat(number: 1)
        
        XCTAssertEqual(heat.number, 1)
        XCTAssertTrue(heat.lanes.isEmpty)
    }
    
    func testMeetLane() {
        let athlete = MeetAthlete(name: "Jane Smith", code: "JS")
        let lane = MeetLane(
            number: 3,
            athlete: athlete,
            isActive: true
        )
        
        XCTAssertEqual(lane.number, 3)
        XCTAssertEqual(lane.athlete?.name, "Jane Smith")
        XCTAssertTrue(lane.isActive)
        XCTAssertNil(lane.result)
    }
    
    func testMeetResult() {
        let result = MeetResult(
            startTime: Date(),
            endTime: Date().addingTimeInterval(60),
            totalTime: 60.0,
            status: .finished
        )
        
        XCTAssertNotNil(result.startTime)
        XCTAssertNotNil(result.endTime)
        XCTAssertEqual(result.totalTime, 60.0)
        XCTAssertTrue(result.splits.isEmpty)
        XCTAssertEqual(result.status, .finished)
    }
    
    func testMeetSplit() {
        let split = MeetSplit(
            distance: 50,
            time: 30.0,
            splitTime: 30.0,
            pace: 60.0,
            notes: "Turn 1"
        )
        
        XCTAssertEqual(split.distance, 50)
        XCTAssertEqual(split.splitTime, 30.0)
        XCTAssertEqual(split.time, 30.0)
        XCTAssertEqual(split.pace, 60.0)
        XCTAssertEqual(split.notes, "Turn 1")
    }
    
    func testMeetAthlete() {
        let athlete = MeetAthlete(
            name: "Bob Johnson",
            code: "BJ",
            year: 16,
            personalBests: []
        )
        
        XCTAssertEqual(athlete.name, "Bob Johnson")
        XCTAssertEqual(athlete.code, "BJ")
        XCTAssertEqual(athlete.year, 16)
        XCTAssertTrue(athlete.personalBests.isEmpty)
    }
    
    func testMeetConfig() {
        let config = MeetModeConfig()
        XCTAssertTrue(config.enableHapticFeedback)
        XCTAssertTrue(config.enableAudioFeedback)
        XCTAssertEqual(config.audioVolume, 0.7)
        XCTAssertTrue(config.autoCalculatePace)
        XCTAssertTrue(config.showPersonalBests)
        XCTAssertTrue(config.enablePBDetection)
        XCTAssertEqual(config.resultHistoryLimit, 100)
    }
    
    func testResultStatus() {
        let notStarted = ResultStatus.notStarted
        let inProgress = ResultStatus.inProgress
        let finished = ResultStatus.finished
        let disqualified = ResultStatus.disqualified
        
        XCTAssertNotEqual(notStarted, inProgress)
        XCTAssertNotEqual(inProgress, finished)
        XCTAssertNotEqual(finished, disqualified)
        XCTAssertNotEqual(notStarted, disqualified)
    }
    
    func testStroke() {
        let freestyle = Stroke.freestyle
        let backstroke = Stroke.backstroke
        let breaststroke = Stroke.breaststroke
        let butterfly = Stroke.butterfly
        let individualMedley = Stroke.individualMedley
        
        XCTAssertNotEqual(freestyle, backstroke)
        XCTAssertNotEqual(backstroke, breaststroke)
        XCTAssertNotEqual(breaststroke, butterfly)
        XCTAssertNotEqual(butterfly, individualMedley)
        XCTAssertNotEqual(freestyle, individualMedley)
    }
}
