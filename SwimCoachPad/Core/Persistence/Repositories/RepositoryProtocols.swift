//
//  RepositoryProtocols.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import Foundation

// MARK: - Base Repository Protocol

protocol BaseRepository {
    associatedtype Entity
    associatedtype DomainModel
    
    func create(_ model: DomainModel) async throws -> DomainModel
    func read(id: UUID) async throws -> DomainModel?
    func update(_ model: DomainModel) async throws -> DomainModel
    func delete(id: UUID) async throws
    func list() async throws -> [DomainModel]
}

// MARK: - Repository Errors

enum RepositoryError: Error, LocalizedError, Equatable {
    case entityNotFound
    case invalidData
    case saveFailed
    case deleteFailed
    case fetchFailed
    case coreDataError(Error)
    
    var errorDescription: String? {
        switch self {
        case .entityNotFound:
            return "Entity not found"
        case .invalidData:
            return "Invalid data provided"
        case .saveFailed:
            return "Failed to save data"
        case .deleteFailed:
            return "Failed to delete data"
        case .fetchFailed:
            return "Failed to fetch data"
        case .coreDataError(let error):
            return "Core Data error: \(error.localizedDescription)"
        }
    }
    
    static func == (lhs: RepositoryError, rhs: RepositoryError) -> Bool {
        switch (lhs, rhs) {
        case (.entityNotFound, .entityNotFound),
             (.invalidData, .invalidData),
             (.saveFailed, .saveFailed),
             (.deleteFailed, .deleteFailed),
             (.fetchFailed, .fetchFailed):
            return true
        case (.coreDataError(let lhsError), .coreDataError(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        default:
            return false
        }
    }
}

// MARK: - Athlete Repository Protocol

protocol AthleteRepositoryProtocol: BaseRepository where Entity == AthleteEntity, DomainModel == Athlete {
    func findByCode(_ code: String) async throws -> Athlete?
    func findByLaneGroup(_ laneGroup: String) async throws -> [Athlete]
    func findByYear(_ year: Int) async throws -> [Athlete]
    func searchByName(_ name: String) async throws -> [Athlete]
}

// MARK: - Session Repository Protocol

protocol SessionRepositoryProtocol: BaseRepository where Entity == SessionEntity, DomainModel == Session {
    func findByDateRange(from: Date, to: Date) async throws -> [Session]
    func findByLocation(_ location: String) async throws -> [Session]
    func findRecent(limit: Int) async throws -> [Session]
    func findByPoolLength(_ poolLength: PoolLength) async throws -> [Session]
}

// MARK: - Series Repository Protocol

protocol SeriesRepositoryProtocol: BaseRepository where Entity == SeriesEntity, DomainModel == Series {
    func findBySession(sessionId: UUID) async throws -> [Series]
    func findBySessionOrdered(sessionId: UUID) async throws -> [Series]
    func findByGroupId(_ groupId: String?) async throws -> [Series]
    func reorderSeries(in sessionId: UUID, newOrder: [UUID]) async throws
}

// MARK: - RepResult Repository Protocol

protocol RepResultRepositoryProtocol: BaseRepository where Entity == RepResultEntity, DomainModel == RepResult {
    func findBySeries(seriesId: UUID) async throws -> [RepResult]
    func findBySession(sessionId: UUID) async throws -> [RepResult]
    func findByDateRange(from: Date, to: Date) async throws -> [RepResult]
    func findByRepIndex(seriesId: UUID, repIndex: Int) async throws -> RepResult?
}

// MARK: - AthleteRep Repository Protocol

protocol AthleteRepRepositoryProtocol: BaseRepository where Entity == AthleteRepEntity, DomainModel == AthleteRep {
    func findByAthlete(athleteId: UUID) async throws -> [AthleteRep]
    func findByRepResult(repResultId: UUID) async throws -> [AthleteRep]
    func findBySession(sessionId: UUID) async throws -> [AthleteRep]
    func findBestTimes(for athleteId: UUID, limit: Int) async throws -> [AthleteRep]
}

// MARK: - Meet Repository Protocol

protocol MeetRepositoryProtocol: BaseRepository where Entity == MeetEntity, DomainModel == Meet {
    func findByDateRange(from: Date, to: Date) async throws -> [Meet]
    func findByLocation(_ location: String) async throws -> [Meet]
    func findUpcoming() async throws -> [Meet]
    func findPast() async throws -> [Meet]
}

// MARK: - Race Repository Protocol

protocol RaceRepositoryProtocol: BaseRepository where Entity == RaceEntity, DomainModel == Race {
    func findByMeet(meetId: UUID) async throws -> [Race]
    func findByAthlete(athleteId: UUID) async throws -> [Race]
    func findByEvent(_ event: String) async throws -> [Race]
    func findByDateRange(from: Date, to: Date) async throws -> [Race]
}
