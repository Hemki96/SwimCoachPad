//
//  CoreDataStack.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import CoreData
import Foundation
import os.log

/// Core Data stack management for SwimCoachPad
final class CoreDataStack: ObservableObject {
    static let shared = CoreDataStack()
    
    // Direct logger usage instead of dependency
    private let logger = os.Logger(subsystem: Bundle.main.bundleIdentifier ?? "SwimCoachPad", category: "CoreData")
    
    private init() {
        container = NSPersistentContainer(name: "SwimCoachPad")
        setupContainer()
    }
    
    // MARK: - Core Data Stack
    
    var container: NSPersistentContainer
    
    var context: NSManagedObjectContext {
        return container.viewContext
    }
    
    var backgroundContext: NSManagedObjectContext {
        return container.newBackgroundContext()
    }
    
    // MARK: - Setup
    
    private func setupContainer() {
        // Always delete existing Core Data files to avoid any migration issues
        deleteExistingCoreDataFiles()
        
        // Configure the store with migration options
        let storeDescription = NSPersistentStoreDescription()
        storeDescription.type = NSSQLiteStoreType
        
        // Force lightweight migration
        storeDescription.setOption(true as NSObject, forKey: NSMigratePersistentStoresAutomaticallyOption)
        storeDescription.setOption(true as NSObject, forKey: NSInferMappingModelAutomaticallyOption)
        
        container.persistentStoreDescriptions = [storeDescription]
        
        container.loadPersistentStores { [weak self] _, error in
            if let error = error {
                self?.logger.error("Failed to load Core Data stack: \(error.localizedDescription)")
                
                // For any error, try to create a completely fresh store
                self?.createFreshStore()
            } else {
                self?.container.viewContext.automaticallyMergesChangesFromParent = true
                self?.container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
                self?.logger.info("Core Data stack loaded successfully")
            }
        }
    }
    
    private func createFreshStore() {
        logger.info("Creating completely fresh Core Data store")
        
        // Delete all existing stores
        for store in container.persistentStoreCoordinator.persistentStores {
            do {
                try container.persistentStoreCoordinator.remove(store)
            } catch {
                logger.error("Failed to remove store: \(error.localizedDescription)")
            }
        }
        
        // Delete all Core Data files again
        deleteExistingCoreDataFiles()
        
        // Create a new store with a unique name to avoid conflicts
        let storeDescription = NSPersistentStoreDescription()
        storeDescription.type = NSSQLiteStoreType
        storeDescription.url = getFreshStoreURL()
        
        container.persistentStoreDescriptions = [storeDescription]
        
        container.loadPersistentStores { [weak self] _, error in
            if let error = error {
                self?.logger.error("Failed to create fresh store: \(error.localizedDescription)")
                fatalError("Core Data stack failed to load after fresh store creation: \(error)")
            } else {
                self?.container.viewContext.automaticallyMergesChangesFromParent = true
                self?.container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
                self?.logger.info("Fresh Core Data store created successfully")
            }
        }
    }
    
    private func getFreshStoreURL() -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let timestamp = Int(Date().timeIntervalSince1970)
        return documentsPath.appendingPathComponent("SwimCoachPad_\(timestamp).sqlite")
    }
    
    private func deleteExistingCoreDataFiles() {
        let fileManager = FileManager.default
        
        // Delete from documents directory
        if let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first {
            do {
                let documentsContents = try fileManager.contentsOfDirectory(at: documentsPath, includingPropertiesForKeys: nil)
                
                for fileURL in documentsContents {
                    let fileName = fileURL.lastPathComponent
                    if fileName.hasSuffix(".sqlite") || 
                       fileName.hasSuffix(".sqlite-shm") || 
                       fileName.hasSuffix(".sqlite-wal") ||
                       fileName.hasSuffix(".sqlite-journal") {
                        try fileManager.removeItem(at: fileURL)
                        logger.info("Preemptively deleted Core Data file: \(fileName)")
                    }
                }
            } catch {
                logger.error("Error deleting Core Data files from documents: \(error.localizedDescription)")
            }
        }
        
        // Delete from library directory
        if let libraryPath = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first {
            do {
                let libraryContents = try fileManager.contentsOfDirectory(at: libraryPath, includingPropertiesForKeys: nil)
                
                for fileURL in libraryContents {
                    let fileName = fileURL.lastPathComponent
                    if fileName.hasSuffix(".sqlite") || 
                       fileName.hasSuffix(".sqlite-shm") || 
                       fileName.hasSuffix(".sqlite-wal") ||
                       fileName.hasSuffix(".sqlite-journal") {
                        try fileManager.removeItem(at: fileURL)
                        logger.info("Preemptively deleted Core Data file from library: \(fileName)")
                    }
                }
            } catch {
                logger.error("Error deleting Core Data files from library: \(error.localizedDescription)")
            }
        }
    }
    

    
    // MARK: - Save Context
    
    func save() {
        let context = container.viewContext
        
        guard context.hasChanges else {
            Logger.data.debug("No changes to save in Core Data context")
            return
        }
        
        do {
            try context.save()
            Logger.data.info("Core Data context saved successfully")
        } catch {
            Logger.data.error("Failed to save Core Data context: \(error.localizedDescription)")
            // In production, you might want to show an alert to the user
            fatalError("Core Data save error: \(error)")
        }
    }
    
    func saveBackground(_ context: NSManagedObjectContext) {
        guard context.hasChanges else {
            Logger.data.debug("No changes to save in background Core Data context")
            return
        }
        
        do {
            try context.save()
            Logger.data.info("Background Core Data context saved successfully")
        } catch {
            Logger.data.error("Failed to save background Core Data context: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Batch Operations
    
    func performBackgroundTask<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) async throws -> T {
        let context = backgroundContext
        
        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                do {
                    let result = try block(context)
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func batchDelete<T: NSManagedObject>(entity: T.Type, predicate: NSPredicate? = nil) throws {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: entity))
        request.predicate = predicate
        
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        deleteRequest.resultType = .resultTypeStatusOnly
        
        do {
            try container.viewContext.execute(deleteRequest)
            Logger.data.info("Batch delete completed for \(String(describing: entity))")
        } catch {
            Logger.data.error("Batch delete failed for \(String(describing: entity)): \(error.localizedDescription)")
            throw error
        }
    }
    
    // MARK: - Development Helpers
    
    #if DEBUG
    func deleteAllData() {
        let entities = container.managedObjectModel.entities
        
        for entity in entities {
            guard let entityName = entity.name else { continue }
            
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
            
            do {
                try container.viewContext.execute(deleteRequest)
                Logger.data.debug("Deleted all data for entity: \(entityName)")
            } catch {
                Logger.data.error("Failed to delete data for entity \(entityName): \(error.localizedDescription)")
            }
        }
        
        save()
        Logger.data.info("All Core Data entities cleared")
    }
    
    func printDatabaseLocation() {
        guard let storeURL = container.persistentStoreCoordinator.persistentStores.first?.url else {
            Logger.data.error("Could not find database location")
            return
        }
        Logger.data.debug("Core Data database location: \(storeURL.path)")
        print("📁 Core Data Database: \(storeURL.path)")
    }
    #endif
}

enum CoreDataError: Error {
    case notFound
    case failedToSave
    case invalidData
}

// MARK: - Entity Extensions

extension AthleteEntity {
    func toDomainModel() -> Athlete {
        return Athlete(
            id: id ?? UUID(),
            name: name ?? "",
            code: code ?? "",
            laneGroup: laneGroup,
            year: year > 0 ? Int(year) : nil,
            notes: notes
        )
    }
    
    func update(from athlete: Athlete) {
        id = athlete.id
        name = athlete.name
        code = athlete.code
        laneGroup = athlete.laneGroup
        year = Int32(athlete.year ?? 0)
        notes = athlete.notes
    }
}

extension SessionEntity {
    func toDomainModel() -> Session {
        return Session(
            id: id ?? UUID(),
            date: date ?? Date(),
            location: location,
            poolLength: PoolLength(rawValue: Int(poolLength)) ?? .short,
            notes: notes
        )
    }
    
    func update(from session: Session) {
        id = session.id
        date = session.date
        location = session.location
        poolLength = Int16(session.poolLength.rawValue)
        notes = session.notes
    }
}

extension SeriesEntity {
    func toDomainModel() -> Series {
        return Series(
            id: id ?? UUID(),
            sessionId: session?.id ?? UUID(),
            label: label ?? "",
            repeats: Int(repeats),
            intervalSec: Int(intervalSec),
            targetPaceSec: targetPaceSec > 0 ? Int(targetPaceSec) : nil,
            restSec: restSec > 0 ? Int(restSec) : nil,
            groupId: groupId,
            order: Int(order)
        )
    }
    
    func update(from series: Series) {
        id = series.id
        label = series.label
        repeats = Int16(series.repeats)
        intervalSec = Int32(series.intervalSec)
        targetPaceSec = Int32(series.targetPaceSec ?? 0)
        restSec = Int32(series.restSec ?? 0)
        groupId = series.groupId
        order = Int16(series.order)
    }
}

extension RepResultEntity {
    func toDomainModel() -> RepResult {
        return RepResult(
            id: id ?? UUID(),
            seriesId: series?.id ?? UUID(),
            repIndex: Int(repIndex),
            startAt: startAt ?? Date(),
            endAt: endAt ?? Date(),
            durationMs: Int(durationMs)
        )
    }
    
    func update(from repResult: RepResult) {
        id = repResult.id
        repIndex = Int16(repResult.repIndex)
        startAt = repResult.startAt
        endAt = repResult.endAt
        durationMs = Int32(repResult.durationMs)
    }
}

extension AthleteRepEntity {
    func toDomainModel() -> AthleteRep {
        return AthleteRep(
            id: id ?? UUID(),
            repResultId: repResult?.id ?? UUID(),
            athleteId: athlete?.id ?? UUID(),
            timeMs: Int(timeMs),
            splitsMs: splitsArray
        )
    }
    
    func update(from athleteRep: AthleteRep) {
        id = athleteRep.id
        timeMs = Int32(athleteRep.timeMs)
        splitsArray = athleteRep.splitsMs
    }
}

extension MeetEntity {
    func toDomainModel() -> Meet {
        return Meet(
            id: id ?? UUID(),
            name: name ?? "",
            date: date ?? Date(),
            poolLength: PoolLength(rawValue: Int(poolLength)) ?? .short,
            location: location
        )
    }
    
    func update(from meet: Meet) {
        id = meet.id
        name = meet.name
        date = meet.date
        poolLength = Int16(meet.poolLength.rawValue)
        location = meet.location
    }
}

extension RaceEntity {
    func toDomainModel() -> Race {
        return Race(
            id: id ?? UUID(),
            meetId: meet?.id ?? UUID(),
            athleteId: athlete?.id ?? UUID(),
            event: event ?? "",
            heat: heat > 0 ? Int(heat) : nil,
            lane: lane > 0 ? Int(lane) : nil,
            startAt: startAt,
            finishAt: finishAt,
            splitsMs: splitsArray
        )
    }
    
    func update(from race: Race) {
        id = race.id
        event = race.event
        heat = Int16(race.heat ?? 0)
        lane = Int16(race.lane ?? 0)
        startAt = race.startAt
        finishAt = race.finishAt
        splitsArray = race.splitsMs
    }
}
