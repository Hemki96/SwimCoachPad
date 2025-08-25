//
//  MeetRepository.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import CoreData
import Foundation

final class MeetRepository: MeetRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - CRUD Operations
    
    func create(_ meet: Meet) async throws -> Meet {
        return try await coreDataStack.performBackgroundTask { context in
            let entity = MeetEntity(context: context)
            entity.update(from: meet)
            
            try context.save()
            return meet
        }
    }
    
    func read(id: UUID) async throws -> Meet? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func update(_ meet: Meet) async throws -> Meet {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", meet.id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            entity.update(from: meet)
            try context.save()
            
            return meet
        }
    }
    
    func delete(id: UUID) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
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
    
    func list() async throws -> [Meet] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \MeetEntity.date, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    // MARK: - Specific Methods
    
    func findByDateRange(from: Date, to: Date) async throws -> [Meet] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
            request.predicate = NSPredicate(
                format: "date >= %@ AND date <= %@",
                from as NSDate,
                to as NSDate
            )
            request.sortDescriptors = [NSSortDescriptor(keyPath: \MeetEntity.date, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByLocation(_ location: String) async throws -> [Meet] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
            request.predicate = NSPredicate(format: "location CONTAINS[cd] %@", location)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \MeetEntity.date, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findUpcoming() async throws -> [Meet] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
            request.predicate = NSPredicate(format: "date >= %@", Date() as NSDate)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \MeetEntity.date, ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findPast() async throws -> [Meet] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<MeetEntity> = MeetEntity.fetchRequest()
            request.predicate = NSPredicate(format: "date < %@", Date() as NSDate)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \MeetEntity.date, ascending: false)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
}
