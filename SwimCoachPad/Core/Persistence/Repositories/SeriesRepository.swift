//
//  SeriesRepository.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import CoreData
import Foundation

final class SeriesRepository: SeriesRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - CRUD Operations
    
    func create(_ series: Series) async throws -> Series {
        return try await coreDataStack.performBackgroundTask { context in
            // First, find the session
            let sessionRequest: NSFetchRequest<SessionEntity> = SessionEntity.fetchRequest()
            sessionRequest.predicate = NSPredicate(format: "id == %@", series.sessionId as CVarArg)
            sessionRequest.fetchLimit = 1
            
            let sessionEntities = try context.fetch(sessionRequest)
            guard let sessionEntity = sessionEntities.first else {
                throw RepositoryError.entityNotFound
            }
            
            let entity = SeriesEntity(context: context)
            entity.update(from: series)
            entity.session = sessionEntity
            
            try context.save()
            return series
        }
    }
    
    func read(id: UUID) async throws -> Series? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func update(_ series: Series) async throws -> Series {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", series.id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            entity.update(from: series)
            try context.save()
            
            return series
        }
    }
    
    func delete(id: UUID) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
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
    
    func list() async throws -> [Series] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
            request.sortDescriptors = [
                NSSortDescriptor(keyPath: \SeriesEntity.session?.date, ascending: false),
                NSSortDescriptor(keyPath: \SeriesEntity.order, ascending: true)
            ]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    // MARK: - Specific Methods
    
    func findBySession(sessionId: UUID) async throws -> [Series] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
            request.predicate = NSPredicate(format: "session.id == %@", sessionId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \SeriesEntity.order, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findBySessionOrdered(sessionId: UUID) async throws -> [Series] {
        return try await findBySession(sessionId: sessionId)
    }
    
    func findByGroupId(_ groupId: String?) async throws -> [Series] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
            
            if let groupId = groupId {
                request.predicate = NSPredicate(format: "groupId == %@", groupId)
            } else {
                request.predicate = NSPredicate(format: "groupId == nil")
            }
            
            request.sortDescriptors = [
                NSSortDescriptor(keyPath: \SeriesEntity.session?.date, ascending: false),
                NSSortDescriptor(keyPath: \SeriesEntity.order, ascending: true)
            ]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func reorderSeries(in sessionId: UUID, newOrder: [UUID]) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
            request.predicate = NSPredicate(format: "session.id == %@", sessionId as CVarArg)
            
            let entities = try context.fetch(request)
            let entityDict = Dictionary(uniqueKeysWithValues: entities.map { ($0.id!, $0) })
            
            for (index, seriesId) in newOrder.enumerated() {
                guard let entity = entityDict[seriesId] else { continue }
                entity.order = Int16(index)
            }
            
            try context.save()
        }
    }
}
