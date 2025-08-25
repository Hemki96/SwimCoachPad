# ADR-001: MVVM Architecture Pattern

## Status
Accepted

## Context
SwimCoachPad benötigt eine skalierbare, testbare Architektur für eine professionelle iPad-App mit komplexer Business Logic für Schwimmtraining.

## Decision
Wir verwenden das **Model-View-ViewModel (MVVM)** Pattern mit SwiftUI und Combine.

## Consequences

### Positive
- **Trennung der Verantwortlichkeiten**: Views (UI), ViewModels (Business Logic), Models (Data)
- **Testbarkeit**: ViewModels können isoliert getestet werden
- **Reaktivität**: @Published Properties ermöglichen automatische UI-Updates
- **SwiftUI Integration**: Native Unterstützung durch @StateObject und @ObservedObject
- **Skalierbarkeit**: Einfache Erweiterung neuer Features

### Negative
- **Komplexität**: Mehr Dateien und Abstraktionsschichten
- **Boilerplate**: ViewModels benötigen @Published Properties
- **Learning Curve**: Team muss MVVM-Konventionen verstehen

## Implementation

### View Layer
```swift
struct TrainingClockView: View {
    @StateObject private var clockManager = TrainingClockManager()
    
    var body: some View {
        // UI-only code, no business logic
    }
}
```

### ViewModel Layer
```swift
@MainActor
final class TrainingClockManager: ObservableObject {
    @Published var timeRemaining: TimeInterval = 0
    @Published var currentPhase: TimerPhase = .work
    
    // Business logic methods
    func startTimer() { /* ... */ }
    func pauseTimer() { /* ... */ }
}
```

### Model Layer
```swift
struct TrainingSession: Identifiable, Codable {
    let id: UUID
    var name: String
    var series: [TrainingSeries]
}
```

## Related ADRs
- ADR-002: Repository Pattern
- ADR-003: Core Data Integration
