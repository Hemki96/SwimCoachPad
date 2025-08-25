//
//  AthleteRepository.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import CoreData
import Foundation

final class AthleteRepository: AthleteRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - CRUD Operations
    
    func create(_ athlete: Athlete) async throws -> Athlete {
        return try await coreDataStack.performBackgroundTask { context in
            let entity = AthleteEntity(context: context)
            entity.update(from: athlete)
            
            try context.save()
            return athlete
        }
    }
    
    func read(id: UUID) async throws -> Athlete? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func update(_ athlete: Athlete) async throws -> Athlete {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", athlete.id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            entity.update(from: athlete)
            try context.save()
            
            return athlete
        }
    }
    
    func delete(id: UUID) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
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
    
    func list() async throws -> [Athlete] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteEntity.name, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    // MARK: - Specific Methods
    
    func findByCode(_ code: String) async throws -> Athlete? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "code == %@", code)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func findByLaneGroup(_ laneGroup: String) async throws -> [Athlete] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "laneGroup == %@", laneGroup)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteEntity.name, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByYear(_ year: Int) async throws -> [Athlete] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "year == %d", year)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteEntity.name, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func searchByName(_ name: String) async throws -> [Athlete] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
            request.predicate = NSPredicate(format: "name CONTAINS[cd] %@", name)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \AthleteEntity.name, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
}


