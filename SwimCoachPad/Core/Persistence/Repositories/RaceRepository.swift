//
//  RaceRepository.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import CoreData
import Foundation

final class RaceRepository: RaceRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - CRUD Operations
    
    func create(_ race: Race) async throws -> Race {
        return try await coreDataStack.performBackgroundTask { context in
            let entity = RaceEntity(context: context)
            entity.update(from: race)
            
            try context.save()
            return race
        }
    }
    
    func read(id: UUID) async throws -> Race? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func update(_ race: Race) async throws -> Race {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", race.id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            entity.update(from: race)
            try context.save()
            
            return race
        }
    }
    
    func delete(id: UUID) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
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
    
    func list() async throws -> [Race] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \RaceEntity.startAt, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    // MARK: - Specific Methods
    
    func findByMeet(meetId: UUID) async throws -> [Race] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.predicate = NSPredicate(format: "meet.id == %@", meetId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \RaceEntity.startAt, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByAthlete(athleteId: UUID) async throws -> [Race] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.predicate = NSPredicate(format: "athlete.id == %@", athleteId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \RaceEntity.startAt, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByEvent(_ event: String) async throws -> [Race] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.predicate = NSPredicate(format: "event == %@", event)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \RaceEntity.startAt, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByAthleteAndEvent(athleteId: UUID, event: String) async throws -> [Race] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.predicate = NSPredicate(
                format: "athlete.id == %@ AND event == %@",
                athleteId as CVarArg,
                event
            )
            request.sortDescriptors = [NSSortDescriptor(keyPath: \RaceEntity.startAt, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByDateRange(from: Date, to: Date) async throws -> [Race] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RaceEntity> = RaceEntity.fetchRequest()
            request.predicate = NSPredicate(format: "startAt >= %@ AND startAt <= %@", from as CVarArg, to as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \RaceEntity.startAt, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
}
