//
//  DomainModels.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import Foundation

// MARK: - Core Domain Models

/// Represents a swimming athlete
struct Athlete: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let code: String
    let laneGroup: String?
    let year: Int?
    let notes: String?
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        laneGroup: String? = nil,
        year: Int? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.code = code
        self.laneGroup = laneGroup
        self.year = year
        self.notes = notes
    }
}

/// Represents a training session
struct Session: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let location: String?
    let poolLength: PoolLength
    let notes: String?
    
    init(
        id: UUID = UUID(),
        date: Date,
        location: String? = nil,
        poolLength: PoolLength,
        notes: String? = nil
    ) {
        self.id = id
        self.date = date
        self.location = location
        self.poolLength = poolLength
        self.notes = notes
    }
}

/// Pool length enumeration
enum PoolLength: Int, CaseIterable, Codable {
    case short = 25
    case long = 50
    
    var displayName: String {
        switch self {
        case .short: return "25m"
        case .long: return "50m"
        }
    }
}

/// Represents a series within a training session
struct Series: Identifiable, Codable, Equatable {
    let id: UUID
    let sessionId: UUID
    let label: String
    let repeats: Int
    let intervalSec: Int
    let targetPaceSec: Int?
    let restSec: Int?
    let groupId: String?
    let order: Int
    
    init(
        id: UUID = UUID(),
        sessionId: UUID,
        label: String,
        repeats: Int,
        intervalSec: Int,
        targetPaceSec: Int? = nil,
        restSec: Int? = nil,
        groupId: String? = nil,
        order: Int
    ) {
        self.id = id
        self.sessionId = sessionId
        self.label = label
        self.repeats = repeats
        self.intervalSec = intervalSec
        self.targetPaceSec = targetPaceSec
        self.restSec = restSec
        self.groupId = groupId
        self.order = order
    }
}

/// Represents the result of a single repetition
struct RepResult: Identifiable, Codable, Equatable {
    let id: UUID
    let seriesId: UUID
    let repIndex: Int
    let startAt: Date
    let endAt: Date
    let durationMs: Int
    
    init(
        id: UUID = UUID(),
        seriesId: UUID,
        repIndex: Int,
        startAt: Date,
        endAt: Date,
        durationMs: Int
    ) {
        self.id = id
        self.seriesId = seriesId
        self.repIndex = repIndex
        self.startAt = startAt
        self.endAt = endAt
        self.durationMs = durationMs
    }
}

/// Represents an athlete's performance in a repetition
struct AthleteRep: Identifiable, Codable, Equatable {
    let id: UUID
    let repResultId: UUID
    let athleteId: UUID
    let timeMs: Int
    let splitsMs: [Int]
    
    init(
        id: UUID = UUID(),
        repResultId: UUID,
        athleteId: UUID,
        timeMs: Int,
        splitsMs: [Int] = []
    ) {
        self.id = id
        self.repResultId = repResultId
        self.athleteId = athleteId
        self.timeMs = timeMs
        self.splitsMs = splitsMs
    }
}

/// Represents a swimming meet/competition
struct Meet: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let date: Date
    let poolLength: PoolLength
    let location: String?
    
    init(
        id: UUID = UUID(),
        name: String,
        date: Date,
        poolLength: PoolLength,
        location: String? = nil
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.poolLength = poolLength
        self.location = location
    }
}

/// Represents a race in a meet
struct Race: Identifiable, Codable, Equatable {
    let id: UUID
    let meetId: UUID
    let athleteId: UUID
    let event: String
    let heat: Int?
    let lane: Int?
    let startAt: Date?
    let finishAt: Date?
    let splitsMs: [Int]
    
    init(
        id: UUID = UUID(),
        meetId: UUID,
        athleteId: UUID,
        event: String,
        heat: Int? = nil,
        lane: Int? = nil,
        startAt: Date? = nil,
        finishAt: Date? = nil,
        splitsMs: [Int] = []
    ) {
        self.id = id
        self.meetId = meetId
        self.athleteId = athleteId
        self.event = event
        self.heat = heat
        self.lane = lane
        self.startAt = startAt
        self.finishAt = finishAt
        self.splitsMs = splitsMs
    }
}

// MARK: - Utility Extensions

extension Athlete {
    var displayName: String {
        return "\(name) (\(code))"
    }
    
    var ageGroup: String? {
        guard let year = year else { return nil }
        let currentYear = Calendar.current.component(.year, from: Date())
        let age = currentYear - year
        return "\(age) years"
    }
}

extension Session {
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

extension Series {
    var formattedInterval: String {
        let minutes = intervalSec / 60
        let seconds = intervalSec % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var formattedTargetPace: String? {
        guard let targetPaceSec = targetPaceSec else { return nil }
        let minutes = targetPaceSec / 60
        let seconds = targetPaceSec % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

extension AthleteRep {
    var formattedTime: String {
        let totalSeconds = timeMs / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        let milliseconds = timeMs % 1000
        return String(format: "%d:%02d.%03d", minutes, seconds, milliseconds)
    }
}

extension Race {
    var duration: TimeInterval? {
        guard let startAt = startAt, let finishAt = finishAt else { return nil }
        return finishAt.timeIntervalSince(startAt)
    }
    
    var formattedDuration: String? {
        guard let duration = duration else { return nil }
        let totalMs = Int(duration * 1000)
        let minutes = totalMs / 60000
        let seconds = (totalMs % 60000) / 1000
        let milliseconds = totalMs % 1000
        return String(format: "%d:%02d.%03d", minutes, seconds, milliseconds)
    }
}
