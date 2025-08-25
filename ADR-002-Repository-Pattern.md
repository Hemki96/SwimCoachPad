# ADR-002: Repository Pattern for Data Access

## Status
Accepted

## Context
Die App benötigt eine abstrakte Datenzugriffsschicht, die Core Data von der Business Logic trennt und Testbarkeit ermöglicht.

## Decision
Wir implementieren das **Repository Pattern** mit protocol-basierten Interfaces für alle Datenzugriffe.

## Consequences

### Positive
- **Abstraktion**: Business Logic kennt keine Core Data Details
- **Testbarkeit**: Mock Repositories für Unit Tests
- **Flexibilität**: Einfacher Wechsel der Datenquelle (Core Data, CloudKit, etc.)
- **Konsistenz**: Einheitliche CRUD-Operationen
- **Error Handling**: Zentralisierte Fehlerbehandlung

### Negative
- **Boilerplate**: Mehr Code für Repository-Implementierungen
- **Komplexität**: Zusätzliche Abstraktionsschicht
- **Performance**: Leicht erhöhter Overhead durch Protocol-Calls

## Implementation

### Base Protocol
```swift
protocol BaseRepository {
    associatedtype Entity
    associatedtype DomainModel
    
    func create(_ model: DomainModel) async throws -> DomainModel
    func read(id: UUID) async throws -> DomainModel?
    func update(_ model: DomainModel) async throws -> DomainModel
    func delete(id: UUID) async throws
    func list() async throws -> [DomainModel]
}
```

### Specific Repository
```swift
protocol AthleteRepositoryProtocol: BaseRepository 
    where Entity == AthleteEntity, DomainModel == Athlete {
    
    func findByCode(_ code: String) async throws -> Athlete?
    func findByLaneGroup(_ laneGroup: String) async throws -> [Athlete]
}

final class AthleteRepository: AthleteRepositoryProtocol {
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // Implementation...
}
```

### Usage in ViewModels
```swift
class AthletesViewModel: ObservableObject {
    private let athleteRepository: AthleteRepositoryProtocol
    
    init(athleteRepository: AthleteRepositoryProtocol = AthleteRepository()) {
        self.athleteRepository = athleteRepository
    }
    
    func loadAthletes() async {
        do {
            athletes = try await athleteRepository.list()
        } catch {
            // Handle error
        }
    }
}
```

## Related ADRs
- ADR-001: MVVM Architecture Pattern
- ADR-003: Core Data Integration
