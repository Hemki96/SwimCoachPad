import Foundation

/// Manages seed data creation for development and testing purposes
final class SeedDataManager {
    static let shared = SeedDataManager()
    
    private let athleteRepository: any AthleteRepositoryProtocol
    private let sessionRepository: any SessionRepositoryProtocol
    private let seriesRepository: any SeriesRepositoryProtocol
    private let repResultRepository: any RepResultRepositoryProtocol
    private let athleteRepRepository: any AthleteRepRepositoryProtocol
    private let meetRepository: any MeetRepositoryProtocol
    private let raceRepository: any RaceRepositoryProtocol
    
    private init(
        athleteRepository: any AthleteRepositoryProtocol = AthleteRepository(),
        sessionRepository: any SessionRepositoryProtocol = SessionRepository(),
        seriesRepository: any SeriesRepositoryProtocol = SeriesRepository(),
        repResultRepository: any RepResultRepositoryProtocol = RepResultRepository(),
        athleteRepRepository: any AthleteRepRepositoryProtocol = AthleteRepRepository(),
        meetRepository: any MeetRepositoryProtocol = MeetRepository(),
        raceRepository: any RaceRepositoryProtocol = RaceRepository()
    ) {
        self.athleteRepository = athleteRepository
        self.sessionRepository = sessionRepository
        self.seriesRepository = seriesRepository
        self.repResultRepository = repResultRepository
        self.athleteRepRepository = athleteRepRepository
        self.meetRepository = meetRepository
        self.raceRepository = raceRepository
    }
    
    /// Check if seed data already exists
    func hasSeedData() async throws -> Bool {
        let athletes = try await athleteRepository.list()
        return athletes.count > 0
    }
    
    /// Create seed data for development
    func createSeedData() async throws {
        // Create Athletes first
        let athletes = try await createSeedAthletes()
        
        // Create Sessions
        let sessions = try await createSeedSessions()
        
        // Create Series for each session
        let allSeries = try await createSeedSeries(for: sessions)
        
        // Skip complex relationships for now to avoid validation errors
        // let repResults = try await createSeedRepResults(for: allSeries)
        // let athleteReps = try await createSeedAthleteReps(for: repResults, athletes: athletes)
    }
    
    private func createSeedAthletes() async throws -> [Athlete] {
        let athleteRepo = AthleteRepository()
        var athletes: [Athlete] = []
        
        let athleteData = [
            ("Max Mustermann", "MAX", "A", 2005, "Team Captain, Freestyle specialist"),
            ("Anna Schmidt", "ANN", "A", 2006, "Butterfly expert, IM swimmer"),
            ("Tom Weber", "TOM", "B", 2005, "Backstroke focus, relay specialist"),
            ("Lisa Müller", "LIS", "B", 2007, "Breaststroke, distance swimmer"),
            ("Paul Fischer", "PAU", "A", 2006, "Sprint specialist, 50m freestyle"),
            ("Sarah Klein", "SAR", "C", 2007, "Distance swimmer, 800m/1500m"),
            ("Felix Bauer", "FEL", "C", 2005, "Medley relay anchor, 200m IM"),
            ("Emma Wagner", "EMM", "B", 2006, "Freestyle sprinter, 100m specialist"),
            ("Lucas Schulz", "LUC", "A", 2007, "Butterfly, 100m/200m"),
            ("Nina Hoffmann", "NIN", "C", 2005, "Backstroke, 100m/200m")
        ]
        
        for (name, code, laneGroup, year, notes) in athleteData {
            let athlete = Athlete(
                name: name,
                code: code,
                laneGroup: laneGroup,
                year: year,
                notes: notes
            )
            
            let savedAthlete = try await athleteRepo.create(athlete)
            athletes.append(savedAthlete)
        }
        
        return athletes
    }
    
    private func createSeedSessions() async throws -> [Session] {
        let sessionRepo = SessionRepository()
        var sessions: [Session] = []
        
        let sessionData = [
            ("Warmup Routine", "Hauptbad", 25, "Standard warmup for all groups"),
            ("Interval Training", "Hauptbad", 25, "High-intensity interval session"),
            ("Technique Focus", "Hauptbad", 25, "Stroke technique and drills"),
            ("Endurance Training", "Olympiabad", 50, "Long distance endurance work"),
            ("Sprint Session", "Hauptbad", 25, "Short distance sprint training"),
            ("Competition Prep", "Wettkampfbad", 50, "Pre-competition preparation")
        ]
        
        for (index, (_, location, poolLength, notes)) in sessionData.enumerated() {
            let session = Session(
                date: Date().addingTimeInterval(TimeInterval(index * 86400)), // Spread over days
                location: location,
                poolLength: poolLength == 25 ? PoolLength.short : PoolLength.long,
                notes: notes
            )
            
            let savedSession = try await sessionRepo.create(session)
            sessions.append(savedSession)
        }
        
        return sessions
    }
    
    private func createSeedSeries(for sessions: [Session]) async throws -> [Series] {
        let seriesRepo = SeriesRepository()
        var allSeries: [Series] = []
        
        let seriesTemplates = [
            // Warmup Routine
            [
                ("Easy Swim", 4, 60, 55, 30),
                ("Drills", 6, 45, nil, 15),
                ("Cool Down", 2, 90, nil, nil)
            ],
            // Interval Training
            [
                ("Sprint 50m", 8, 90, 35, 45),
                ("Endurance 200m", 4, 180, 140, 60),
                ("Recovery", 2, 120, nil, nil)
            ],
            // Technique Focus
            [
                ("Butterfly Drills", 6, 60, nil, 20),
                ("Backstroke", 4, 75, 65, 30),
                ("Breaststroke", 4, 75, 70, 30),
                ("Freestyle", 4, 60, 50, 20)
            ],
            // Endurance Training
            [
                ("Warmup 400m", 2, 300, 240, 60),
                ("Main Set 800m", 3, 600, 480, 120),
                ("Cool Down 200m", 2, 180, nil, nil)
            ],
            // Sprint Session
            [
                ("25m Sprints", 10, 45, 20, 25),
                ("50m Sprints", 6, 90, 35, 45),
                ("Recovery", 2, 120, nil, nil)
            ],
            // Competition Prep
            [
                ("Race Pace 100m", 4, 120, 65, 60),
                ("Start Practice", 8, 60, nil, 30),
                ("Cool Down", 2, 90, nil, nil)
            ]
        ]
        
        for (sessionIndex, session) in sessions.enumerated() {
            let template = seriesTemplates[sessionIndex % seriesTemplates.count]
            
            for (index, (label, repeats, intervalSec, targetPaceSec, restSec)) in template.enumerated() {
                let series = Series(
                    sessionId: session.id,
                    label: label,
                    repeats: repeats,
                    intervalSec: intervalSec,
                    targetPaceSec: targetPaceSec,
                    restSec: restSec,
                    groupId: nil,
                    order: index
                )
                
                let savedSeries = try await seriesRepo.create(series)
                allSeries.append(savedSeries)
            }
        }
        
        return allSeries
    }
    
    private func createSeedRepResults(for series: [Series]) async throws -> [RepResult] {
        let repResultRepo = RepResultRepository()
        var allRepResults: [RepResult] = []
        
        for series in series.prefix(3) { // Create results for first 3 series
            for repIndex in 0..<min(series.repeats, 3) { // Create results for first 3 reps
                let repResult = RepResult(
                    seriesId: series.id,
                    repIndex: repIndex,
                    startAt: Date().addingTimeInterval(TimeInterval(repIndex * series.intervalSec)),
                    endAt: Date().addingTimeInterval(TimeInterval(repIndex * series.intervalSec + 45)), // 45 seconds duration
                    durationMs: 45000
                )
                
                let savedRepResult = try await repResultRepo.create(repResult)
                allRepResults.append(savedRepResult)
            }
        }
        
        return allRepResults
    }
    
    private func createSeedAthleteReps(for repResults: [RepResult], athletes: [Athlete]) async throws -> [AthleteRep] {
        let athleteRepRepo = AthleteRepRepository()
        var allAthleteReps: [AthleteRep] = []
        
        for repResult in repResults.prefix(5) { // Create athlete reps for first 5 rep results
            for athlete in athletes.prefix(3) { // Create for first 3 athletes
                let athleteRep = AthleteRep(
                    repResultId: repResult.id,
                    athleteId: athlete.id,
                    timeMs: 45000 + Int.random(in: -5000...5000), // Random time variation
                    splitsMs: [15000, 30000, 45000] // Example splits
                )
                
                let savedAthleteRep = try await athleteRepRepo.create(athleteRep)
                allAthleteReps.append(savedAthleteRep)
            }
        }
        
        return allAthleteReps
    }
    
    // MARK: - Create sample training sessions for TrainingClock
    
    func createSampleTrainingSessions() -> [TrainingSession] {
        return [
            TrainingSession(
                name: "Warmup Routine",
                series: [
                    TrainingSeries(label: "Easy Swim", repeats: 4, intervalSec: 60, targetPaceSec: 55, restSec: 30),
                    TrainingSeries(label: "Drills", repeats: 6, intervalSec: 45, targetPaceSec: nil, restSec: 15),
                    TrainingSeries(label: "Cool Down", repeats: 2, intervalSec: 90, targetPaceSec: nil, restSec: nil)
                ],
                groups: [
                    TrainingGroup(name: "Gruppe A", intervalSec: 60),
                    TrainingGroup(name: "Gruppe B", intervalSec: 75)
                ]
            ),
            TrainingSession(
                name: "Interval Training",
                series: [
                    TrainingSeries(label: "Sprint 50m", repeats: 8, intervalSec: 90, targetPaceSec: 35, restSec: 45),
                    TrainingSeries(label: "Endurance 200m", repeats: 4, intervalSec: 180, targetPaceSec: 140, restSec: 60),
                    TrainingSeries(label: "Recovery", repeats: 2, intervalSec: 120, targetPaceSec: nil, restSec: nil)
                ],
                groups: [
                    TrainingGroup(name: "Sprint", intervalSec: 90),
                    TrainingGroup(name: "Distance", intervalSec: 180)
                ]
            ),
            TrainingSession(
                name: "Technique Focus",
                series: [
                    TrainingSeries(label: "Butterfly Drills", repeats: 6, intervalSec: 60, targetPaceSec: nil, restSec: 20),
                    TrainingSeries(label: "Backstroke", repeats: 4, intervalSec: 75, targetPaceSec: 65, restSec: 30),
                    TrainingSeries(label: "Breaststroke", repeats: 4, intervalSec: 75, targetPaceSec: 70, restSec: 30),
                    TrainingSeries(label: "Freestyle", repeats: 4, intervalSec: 60, targetPaceSec: 50, restSec: 20)
                ],
                groups: [
                    TrainingGroup(name: "Technique", intervalSec: 75)
                ]
            ),
            TrainingSession(
                name: "Competition Prep",
                series: [
                    TrainingSeries(label: "Race Pace 100m", repeats: 4, intervalSec: 120, targetPaceSec: 65, restSec: 60),
                    TrainingSeries(label: "Start Practice", repeats: 8, intervalSec: 60, targetPaceSec: nil, restSec: 30),
                    TrainingSeries(label: "Cool Down", repeats: 2, intervalSec: 90, targetPaceSec: nil, restSec: nil)
                ],
                groups: [
                    TrainingGroup(name: "Competition", intervalSec: 120)
                ]
            )
        ]
    }
    
    // MARK: - Create sample athletes for StopWatch
    
    func createSampleStopWatchAthletes() -> [StopWatchAthlete] {
        return [
            StopWatchAthlete(name: "Max Mustermann", code: "MAX", lane: 1),
            StopWatchAthlete(name: "Anna Schmidt", code: "ANN", lane: 2),
            StopWatchAthlete(name: "Tom Weber", code: "TOM", lane: 3),
            StopWatchAthlete(name: "Lisa Müller", code: "LIS", lane: 4),
            StopWatchAthlete(name: "Paul Fischer", code: "PAU", lane: 5),
            StopWatchAthlete(name: "Sarah Klein", code: "SAR", lane: 6),
            StopWatchAthlete(name: "Felix Bauer", code: "FEL", lane: 7),
            StopWatchAthlete(name: "Emma Wagner", code: "EMM", lane: 8)
        ]
    }
    
    // MARK: - Create sample meets for MeetMode
    
    func createSampleMeets() -> [MeetModeMeet] {
        return [
            MeetModeMeet(
                name: "Stadtmeisterschaften 2025",
                poolLength: .short
            ),
            MeetModeMeet(
                name: "Landesmeisterschaften",
                poolLength: .long
            ),
            MeetModeMeet(
                name: "Friendly Match vs. Nachbarverein",
                poolLength: .short
            ),
            MeetModeMeet(
                name: "Jugendmeisterschaften",
                poolLength: .short
            )
        ]
    }
}