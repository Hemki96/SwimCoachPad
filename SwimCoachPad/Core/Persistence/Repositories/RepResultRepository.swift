import CoreData
import Foundation

final class RepResultRepository: RepResultRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - CRUD Operations
    
    func create(_ repResult: RepResult) async throws -> RepResult {
        return try await coreDataStack.performBackgroundTask { context in
            // First, find the series
            let seriesRequest: NSFetchRequest<SeriesEntity> = SeriesEntity.fetchRequest()
            seriesRequest.predicate = NSPredicate(format: "id == %@", repResult.seriesId as CVarArg)
            seriesRequest.fetchLimit = 1
            
            let seriesEntities = try context.fetch(seriesRequest)
            guard let seriesEntity = seriesEntities.first else {
                throw RepositoryError.entityNotFound
            }
            
            let entity = RepResultEntity(context: context)
            entity.update(from: repResult)
            entity.series = seriesEntity
            
            try context.save()
            return repResult
        }
    }
    
    func read(id: UUID) async throws -> RepResult? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
    
    func update(_ repResult: RepResult) async throws -> RepResult {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", repResult.id as CVarArg)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            guard let entity = entities.first else {
                throw RepositoryError.entityNotFound
            }
            
            entity.update(from: repResult)
            try context.save()
            
            return repResult
        }
    }
    
    func delete(id: UUID) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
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
    
    func list() async throws -> [RepResult] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(key: "startAt", ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    // MARK: - Custom Queries
    
    func findBySeries(seriesId: UUID) async throws -> [RepResult] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
            request.predicate = NSPredicate(format: "series.id == %@", seriesId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(key: "repIndex", ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findBySession(sessionId: UUID) async throws -> [RepResult] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
            request.predicate = NSPredicate(format: "series.session.id == %@", sessionId as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(key: "startAt", ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByDateRange(from: Date, to: Date) async throws -> [RepResult] {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
            request.predicate = NSPredicate(format: "startAt >= %@ AND startAt <= %@", from as CVarArg, to as CVarArg)
            request.sortDescriptors = [NSSortDescriptor(key: "startAt", ascending: true)]
            
            let entities = try context.fetch(request)
            return entities.map { $0.toDomainModel() }
        }
    }
    
    func findByRepIndex(seriesId: UUID, repIndex: Int) async throws -> RepResult? {
        return try await coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<RepResultEntity> = RepResultEntity.fetchRequest()
            request.predicate = NSPredicate(format: "series.id == %@ AND repIndex == %d", seriesId as CVarArg, repIndex)
            request.fetchLimit = 1
            
            let entities = try context.fetch(request)
            return entities.first?.toDomainModel()
        }
    }
}


