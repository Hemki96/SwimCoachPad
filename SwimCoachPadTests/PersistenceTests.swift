//
//  PersistenceTests.swift
//  SwimCoachPadTests
//
//  Created by Christian Hemker on 25.08.25.
//

import XCTest
@testable import SwimCoachPad

final class PersistenceTests: XCTestCase {
    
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
    
    func testRepResult() {
        let session = Session(date: Date(), location: "Test Pool", poolLength: .short)
        let series = Series(sessionId: session.id, label: "Test Series", repeats: 5, intervalSec: 60, order: 1)
        
        let repResult = RepResult(seriesId: series.id, repIndex: 1, startAt: Date(), endAt: Date().addingTimeInterval(60), durationMs: 60000)
        XCTAssertEqual(repResult.repIndex, 1)
        XCTAssertNotNil(repResult.startAt)
        XCTAssertNotNil(repResult.endAt)
        XCTAssertEqual(repResult.durationMs, 60000)
    }
    
    func testBackupDataStructure() {
        let athlete = Athlete(name: "Test Athlete", code: "TA")
        let session = Session(date: Date(), location: "Test Pool", poolLength: .short)
        let series = Series(sessionId: session.id, label: "Test Series", repeats: 5, intervalSec: 60, order: 1)
        
        let backupData = BackupData(
            version: "1.0",
            createdAt: Date(),
            athletes: [athlete],
            sessions: [session],
            series: [series],
            repResults: [],
            athleteReps: [],
            meets: [],
            races: []
        )
        
        XCTAssertEqual(backupData.version, "1.0")
        XCTAssertEqual(backupData.athletes.count, 1)
        XCTAssertEqual(backupData.sessions.count, 1)
        XCTAssertEqual(backupData.series.count, 1)
    }
    
    func testMergeStrategy() {
        // Test merge strategy enum
        let replace = MergeStrategy.replace
        let merge = MergeStrategy.merge
        let addOnly = MergeStrategy.addOnly
        
        XCTAssertNotEqual(replace, merge)
        XCTAssertNotEqual(merge, addOnly)
        XCTAssertNotEqual(replace, addOnly)
    }
    
    func testBackupInfo() {
        let url = URL(fileURLWithPath: "/test/backup.json")
        let backupInfo = BackupInfo(
            url: url,
            filename: "backup.json",
            createdAt: Date(),
            fileSize: 1024
        )
        
        XCTAssertEqual(backupInfo.url, url)
        XCTAssertEqual(backupInfo.filename, "backup.json")
        XCTAssertEqual(backupInfo.fileSize, 1024)
        XCTAssertFalse(backupInfo.formattedFileSize.isEmpty)
    }
    
    func testRepositoryError() {
        let notFound = RepositoryError.entityNotFound
        let invalidData = RepositoryError.invalidData
        let saveFailed = RepositoryError.saveFailed
        let deleteFailed = RepositoryError.deleteFailed
        let fetchFailed = RepositoryError.fetchFailed
        
        XCTAssertNotEqual(notFound, invalidData)
        XCTAssertNotEqual(saveFailed, deleteFailed)
        XCTAssertNotEqual(fetchFailed, notFound)
    }
}
