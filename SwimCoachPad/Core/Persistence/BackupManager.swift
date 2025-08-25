import Foundation
import CoreData

/// Manages JSON backup and restore functionality for SwimCoachPad
final class BackupManager: ObservableObject {
    static let shared = BackupManager()
    
    private let coreDataStack: CoreDataStack
    private let fileManager = FileManager.default
    
    private init(coreDataStack: CoreDataStack = CoreDataStack.shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - Backup Directory Management
    
    private var backupDirectory: URL {
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsPath.appendingPathComponent("Backups")
    }
    
    private func ensureBackupDirectory() throws {
        if !fileManager.fileExists(atPath: backupDirectory.path) {
            try fileManager.createDirectory(at: backupDirectory, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - Session-Specific Backups
    
    /// Create a backup for a specific session
    func createSessionBackup(for session: Session) async throws -> URL {
        try ensureBackupDirectory()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd"
        let dateString = dateFormatter.string(from: session.date)
        
        let filename = "session-\(dateString).json"
        let backupURL = backupDirectory.appendingPathComponent(filename)
        
        let backupData = try await createBackupData(for: session)
        let jsonData = try JSONEncoder().encode(backupData)
        
        try jsonData.write(to: backupURL)
        Logger.data.info("Session backup created: \(backupURL.path)")
        
        return backupURL
    }
    
    /// Create backup data for a specific session
    private func createBackupData(for session: Session) async throws -> BackupData {
        let athleteRepo = AthleteRepository()
        let seriesRepo = SeriesRepository()
        let repResultRepo = RepResultRepository()
        let athleteRepRepo = AthleteRepRepository()
        
        // Get all related data for this session
        let series = try await seriesRepo.findBySession(sessionId: session.id)
        let repResults = try await repResultRepo.findBySession(sessionId: session.id)
        let athleteReps = try await athleteRepRepo.findBySession(sessionId: session.id)
        
        // Get all athletes referenced in this session
        let athleteIds = Set(athleteReps.map { $0.athleteId })
        let athletes = try await withThrowingTaskGroup(of: Athlete.self) { group in
            for athleteId in athleteIds {
                group.addTask {
                    return try await athleteRepo.read(id: athleteId) ?? Athlete(name: "Unknown", code: "UNK")
                }
            }
            
            var results: [Athlete] = []
            for try await athlete in group {
                results.append(athlete)
            }
            return results
        }
        
        return BackupData(
            version: "1.0",
            createdAt: Date(),
            athletes: athletes,
            sessions: [session],
            series: series,
            repResults: repResults,
            athleteReps: athleteReps,
            meets: [],
            races: []
        )
    }
    
    // MARK: - Full Database Backups
    
    /// Create a full database backup
    func createFullBackup() async throws -> URL {
        try ensureBackupDirectory()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd-HHmmss"
        let timestamp = dateFormatter.string(from: Date())
        
        let filename = "swimcoachpad-backup-\(timestamp).json"
        let backupURL = backupDirectory.appendingPathComponent(filename)
        
        let backupData = try await createFullBackupData()
        let jsonData = try JSONEncoder().encode(backupData)
        
        try jsonData.write(to: backupURL)
        Logger.data.info("Full backup created: \(backupURL.path)")
        
        return backupURL
    }
    
    /// Create full backup data
    private func createFullBackupData() async throws -> BackupData {
        let athleteRepo = AthleteRepository()
        let sessionRepo = SessionRepository()
        let seriesRepo = SeriesRepository()
        let repResultRepo = RepResultRepository()
        let athleteRepRepo = AthleteRepRepository()
        let meetRepo = MeetRepository()
        let raceRepo = RaceRepository()
        
        async let athletes = athleteRepo.list()
        async let sessions = sessionRepo.list()
        async let series = seriesRepo.list()
        async let repResults = repResultRepo.list()
        async let athleteReps = athleteRepRepo.list()
        async let meets = meetRepo.list()
        async let races = raceRepo.list()
        
        let (athletesResult, sessionsResult, seriesResult, repResultsResult, athleteRepsResult, meetsResult, racesResult) = try await (athletes, sessions, series, repResults, athleteReps, meets, races)
        
        return BackupData(
            version: "1.0",
            createdAt: Date(),
            athletes: athletesResult,
            sessions: sessionsResult,
            series: seriesResult,
            repResults: repResultsResult,
            athleteReps: athleteRepsResult,
            meets: meetsResult,
            races: racesResult
        )
    }
    
    // MARK: - Restore Functionality
    
    /// Restore data from a backup file
    func restoreFromBackup(at url: URL, mergeStrategy: MergeStrategy = .replace) async throws {
        let jsonData = try Data(contentsOf: url)
        let backupData = try JSONDecoder().decode(BackupData.self, from: jsonData)
        
        try await restoreBackupData(backupData, mergeStrategy: mergeStrategy)
        Logger.data.info("Backup restored from: \(url.path)")
    }
    
    /// Restore backup data with specified merge strategy
    private func restoreBackupData(_ backupData: BackupData, mergeStrategy: MergeStrategy) async throws {
        switch mergeStrategy {
        case .replace:
            try await replaceAllData(with: backupData)
        case .merge:
            try await mergeData(with: backupData)
        case .addOnly:
            try await addOnlyNewData(from: backupData)
        }
    }
    
    /// Replace all existing data with backup data
    private func replaceAllData(with backupData: BackupData) async throws {
        // Clear existing data
        try await clearAllData()
        
        // Restore new data
        try await restoreData(backupData)
    }
    
    /// Merge backup data with existing data
    private func mergeData(with backupData: BackupData) async throws {
        // For merge strategy, we need to handle conflicts
        // This is a simplified implementation
        try await restoreData(backupData)
    }
    
    /// Add only new data (skip existing)
    private func addOnlyNewData(from backupData: BackupData) async throws {
        // This would require checking for existing entities
        // For now, we'll use merge strategy
        try await mergeData(with: backupData)
    }
    
    /// Restore data to Core Data
    private func restoreData(_ backupData: BackupData) async throws {
        let athleteRepo = AthleteRepository()
        let sessionRepo = SessionRepository()
        let seriesRepo = SeriesRepository()
        let repResultRepo = RepResultRepository()
        let athleteRepRepo = AthleteRepRepository()
        let meetRepo = MeetRepository()
        let raceRepo = RaceRepository()
        
        // Restore in dependency order
        try await withThrowingTaskGroup(of: Void.self) { group in
            // Athletes first (no dependencies)
            for athlete in backupData.athletes {
                group.addTask {
                    _ = try await athleteRepo.create(athlete)
                }
            }
            
            // Sessions (no dependencies)
            for session in backupData.sessions {
                group.addTask {
                    _ = try await sessionRepo.create(session)
                }
            }
            
            // Meets (no dependencies)
            for meet in backupData.meets {
                group.addTask {
                    _ = try await meetRepo.create(meet)
                }
            }
            
            try await group.waitForAll()
        }
        
        try await withThrowingTaskGroup(of: Void.self) { group in
            // Series (depends on sessions)
            for series in backupData.series {
                group.addTask {
                    _ = try await seriesRepo.create(series)
                }
            }
            
            // Races (depends on meets)
            for race in backupData.races {
                group.addTask {
                    _ = try await raceRepo.create(race)
                }
            }
            
            try await group.waitForAll()
        }
        
        try await withThrowingTaskGroup(of: Void.self) { group in
            // RepResults (depends on series)
            for repResult in backupData.repResults {
                group.addTask {
                    _ = try await repResultRepo.create(repResult)
                }
            }
            
            // AthleteReps (depends on repResults and athletes)
            for athleteRep in backupData.athleteReps {
                group.addTask {
                    _ = try await athleteRepRepo.create(athleteRep)
                }
            }
            
            try await group.waitForAll()
        }
    }
    
    /// Clear all existing data
    private func clearAllData() async throws {
        try await coreDataStack.performBackgroundTask { context in
            let entities = context.persistentStoreCoordinator?.managedObjectModel.entities ?? []
            
            for entity in entities {
                guard let entityName = entity.name else { continue }
                
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
                let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
                
                try context.execute(deleteRequest)
            }
            
            try context.save()
        }
    }
    
    // MARK: - Backup Management
    
    /// List all available backups
    func listBackups() throws -> [BackupInfo] {
        try ensureBackupDirectory()
        
        let contents = try fileManager.contentsOfDirectory(at: backupDirectory, includingPropertiesForKeys: [.creationDateKey, .fileSizeKey])
        
        return contents.compactMap { url in
            guard url.pathExtension == "json" else { return nil }
            
            let attributes = try? fileManager.attributesOfItem(atPath: url.path)
            let creationDate = attributes?[.creationDate] as? Date ?? Date()
            let fileSize = attributes?[.size] as? Int64 ?? 0
            
            return BackupInfo(
                url: url,
                filename: url.lastPathComponent,
                createdAt: creationDate,
                fileSize: fileSize
            )
        }.sorted { $0.createdAt > $1.createdAt }
    }
    
    /// Delete a backup file
    func deleteBackup(at url: URL) throws {
        try fileManager.removeItem(at: url)
        Logger.data.info("Backup deleted: \(url.path)")
    }
}

// MARK: - Supporting Types

struct BackupData: Codable {
    let version: String
    let createdAt: Date
    let athletes: [Athlete]
    let sessions: [Session]
    let series: [Series]
    let repResults: [RepResult]
    let athleteReps: [AthleteRep]
    let meets: [Meet]
    let races: [Race]
}

struct BackupInfo {
    let url: URL
    let filename: String
    let createdAt: Date
    let fileSize: Int64
    
    var formattedFileSize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: fileSize)
    }
}

enum MergeStrategy {
    case replace    // Replace all existing data
    case merge      // Merge with existing data (handle conflicts)
    case addOnly    // Only add new data (skip existing)
}

enum BackupError: Error {
    case backupDirectoryCreationFailed
    case backupFileNotFound
    case invalidBackupFormat
    case restoreFailed
    case fileSystemError
}
