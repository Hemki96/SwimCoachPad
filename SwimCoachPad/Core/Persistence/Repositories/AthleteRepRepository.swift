//
//  AthleteRepRepository.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import CoreData
import Foundation

final class AthleteRepRepository: AthleteRepRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - CRUD Operations
    
    func create(_ athleteRep: AthleteRep) async throws -> AthleteRep {
        return try await coreDataStack.performBackgroundTask { context in
            let entity = AthleteRepEntity(context: context)
            entity.update(from: athleteRep)
            
            try context.save()
            return athleteRep
        }
    }
    
    func read(id: UUID) async throws -> AthleteRep? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func update(_ athleteRep: AthleteRep) async throws -> AthleteRep {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", athleteRep.id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            entity.update(from: athleteRep)
            try context.save()
            
            return athleteRep
        }
    }
    
    func delete(id: UUID) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            context.delete(entity)
            try context.save()
        }
    }
    
    func list() async throws -> [AthleteRep] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteRepEntity.timeMs, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    // MARK: - Specific Methods
    
    func findByAthlete(athleteId: UUID) async throws -> [AthleteRep] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.predicate = NSPredicate(format: "athlete.id == %@", athleteId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteRepEntity.timeMs, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByRepResult(repResultId: UUID) async throws -> [AthleteRep] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.predicate = NSPredicate(format: "repResult.id == %@", repResultId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteRepEntity.timeMs, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findBySession(sessionId: UUID) async throws -> [AthleteRep] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.predicate = NSPredicate(format: "repResult.series.session.id == %@", sessionId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteRepEntity.timeMs, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findBestTimes(for athleteId: UUID, limit: Int) async throws -> [AthleteRep] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteRepEntity> = AthleteRepEntity.fetchRequest()
            request.predicate = NSPredicate(format: "athlete.id == %@", athleteId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteRepEntity.timeMs, ascending: true)]
            request.fetchLimit = limit
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
}
