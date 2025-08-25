//
//  SessionRepository.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import CoreData
import Foundation

final class SessionRepository: SessionRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - CRUD Operations
    
    func create(_ session: Session) async throws -> Session {
        return try await coreDataStack.performBackgroundTask { context in
            let entity = SessionEntity(context: context)
            entity.update(from: session)
            
            try context.save()
            return session
        }
    }
    
    func read(id: UUID) async throws -> Session? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func update(_ session: Session) async throws -> Session {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", session.id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            entity.update(from: session)
            try context.save()
            
            return session
        }
    }
    
    func delete(id: UUID) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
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
    
    func list() async throws -> [Session] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \SessionEntity.date, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    // MARK: - Specific Methods
    
    func findByDateRange(from: Date, to: Date) async throws -> [Session] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            request.predicate = NSPredicate(format: "date >= %@ AND date <= %@", from as CVarArg, to as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \SessionEntity.date, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByLocation(_ location: String) async throws -> [Session] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            request.predicate = NSPredicate(format: "location CONTAINS[cd] %@", location)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \SessionEntity.date, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findRecent(limit: Int) async throws -> [Session] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \SessionEntity.date, ascending: false)]
            request.fetchLimit = limit
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByPoolLength(_ poolLength: PoolLength) async throws -> [Session] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            request.predicate = NSPredicate(format: "poolLength == %d", poolLength.rawValue)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \SessionEntity.date, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
}
