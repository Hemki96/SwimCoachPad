# ADR-003: Core Data Integration

## Status
Accepted

## Context
Die App benötigt eine robuste, performante Datenpersistierung für komplexe Beziehungen zwischen Athleten, Sessions, Series und Results.

## Decision
Wir verwenden **Core Data** als primäre Datenpersistierung mit automatischer Verschlüsselung und Background Contexts.

## Consequences

### Positive
- **Performance**: Optimierte Datenbank-Engine mit Caching
- **Beziehungen**: Native Unterstützung für komplexe Entity-Relationships
- **Verschlüsselung**: Automatische Datenverschlüsselung
- **Migration**: Einfache Schema-Evolution
- **iOS Integration**: Native iOS-Framework mit guter Performance

### Negative
- **Komplexität**: Steile Learning Curve für Core Data
- **Debugging**: Schwierige Fehlersuche bei Core Data Problemen
- **Threading**: Komplexe Thread-Safety mit ManagedObjectContext
- **Vendor Lock-in**: Apple-spezifische Lösung

## Implementation

### Core Data Stack
```swift
final class CoreDataStack: ObservableObject {
    static let shared = CoreDataStack()
    
    lazy var container: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "SwimCoachPad")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return container.viewContext
    }
    
    var backgroundContext: NSManagedObjectContext {
        return container.newBackgroundContext()
    }
}
```

### Entity Mapping
```swift
extension AthleteEntity {
    func update(from athlete: Athlete) {
        self.id = athlete.id
        self.name = athlete.name
        self.code = athlete.code
        self.laneGroup = athlete.laneGroup
        self.year = Int16(athlete.year ?? 0)
        self.notes = athlete.notes
    }
    
    func toDomainModel() -> Athlete {
        return Athlete(
            id: self.id ?? UUID(),
            name: self.name ?? "",
            code: self.code ?? "",
            laneGroup: self.laneGroup,
            year: self.year > 0 ? Int(self.year) : nil,
            notes: self.notes
        )
    }
}
```

### Background Operations
```swift
func performBackgroundTask<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) async throws -> T {
    return try await withCheckedThrowingContinuation { continuation in
        container.performBackgroundTask { context in
            do {
                let result = try block(context)
                continuation.resume(returning: result)
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
```

## Related ADRs
- ADR-001: MVVM Architecture Pattern
- ADR-002: Repository Pattern
