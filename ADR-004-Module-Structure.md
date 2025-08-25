# ADR-004: Module Structure and Directory Organization

## Status
Accepted

## Context
Die aktuelle Projektstruktur vermischt UI, Business Logic und Data Access in einzelnen Feature-Ordnern. Dies erschwert die Wartung, Testbarkeit und Skalierbarkeit.

## Decision
Wir implementieren eine **Feature-basierte Modulaufteilung** mit klarer Trennung zwischen Views, ViewModels und Models innerhalb jedes Features.

## Consequences

### Positive
- **Klare Verantwortlichkeiten**: Views/, ViewModels/, Models/ Unterordner
- **Einfache Navigation**: Entwickler finden schnell relevante Dateien
- **Skalierbarkeit**: Neue Features folgen der gleichen Struktur
- **Testbarkeit**: ViewModels können isoliert getestet werden
- **Teamarbeit**: Parallele Entwicklung ohne Konflikte

### Negative
- **Mehr Verzeichnisse**: Tiefere Ordnerstruktur
- **Migration**: Bestehende Dateien müssen verschoben werden
- **Learning Curve**: Team muss neue Struktur verstehen

## Implementation

### Neue Verzeichnisstruktur
```
SwimCoachPad/
├── App/
│   ├── SwimCoachPadApp.swift
│   └── ContentView.swift
│
├── Features/
│   ├── TrainingClock/
│   │   ├── Views/
│   │   │   ├── TrainingClockView.swift
│   │   │   ├── BigClockView.swift
│   │   │   ├── MultiTimerView.swift
│   │   │   ├── TrainingControls.swift
│   │   │   └── SeriesEditor.swift
│   │   ├── ViewModels/
│   │   │   └── TrainingClockViewModel.swift
│   │   └── Models/
│   │       └── TrainingModels.swift
│   │
│   ├── StopWatch/
│   │   ├── Views/
│   │   │   ├── StopWatchView.swift
│   │   │   ├── AthletesGridView.swift
│   │   │   ├── AnalyticsView.swift
│   │   │   └── SessionEditorView.swift
│   │   ├── ViewModels/
│   │   │   └── StopWatchViewModel.swift
│   │   └── Models/
│   │       └── StopWatchModels.swift
│   │
│   ├── MeetMode/
│   │   ├── Views/
│   │   │   ├── MeetModeView.swift
│   │   │   ├── MeetModeTimingView.swift
│   │   │   └── MeetModeEditors.swift
│   │   ├── ViewModels/
│   │   │   └── MeetModeViewModel.swift
│   │   └── Models/
│   │       └── MeetModeModels.swift
│   │
│   ├── Analysis/
│   │   ├── Views/
│   │   │   ├── AnalysisView.swift
│   │   │   ├── ChartComponents.swift
│   │   │   └── TableComponents.swift
│   │   ├── ViewModels/
│   │   │   └── AnalysisViewModel.swift
│   │   └── Models/
│   │       └── AnalysisModels.swift
│   │
│   ├── Athletes/
│   │   ├── Views/
│   │   │   ├── AthletesView.swift
│   │   │   └── AddAthleteView.swift
│   │   ├── ViewModels/
│   │   │   └── AthletesViewModel.swift
│   │   └── Models/
│   │       └── AthleteModels.swift
│   │
│   ├── DesignSystem/
│   │   ├── Views/
│   │   │   └── DesignSystemShowcaseView.swift
│   │   └── Components/
│   │       └── Components.swift
│   │
│   └── Timer/
│       ├── Views/
│       │   └── TimerView.swift
│       ├── ViewModels/
│       │   └── TimerViewModel.swift
│       └── Models/
│           └── TimerModels.swift
│
├── Core/
│   ├── Models/
│   │   └── DomainModels.swift
│   ├── Persistence/
│   │   ├── CoreDataStack.swift
│   │   ├── BackupManager.swift
│   │   ├── SeedDataManager.swift
│   │   └── Repositories/
│   │       ├── RepositoryProtocols.swift
│   │       ├── AthleteRepository.swift
│   │       ├── SessionRepository.swift
│   │       ├── SeriesRepository.swift
│   │       ├── RepResultRepository.swift
│   │       ├── AthleteRepRepository.swift
│   │       ├── MeetRepository.swift
│   │       └── RaceRepository.swift
│   ├── Export/
│   │   ├── ExportManager.swift
│   │   ├── CSVExporter.swift
│   │   ├── JSONExporter.swift
│   │   └── PDFExporter.swift
│   ├── Sync/
│   │   ├── SyncManager.swift
│   │   └── CloudKitSync.swift
│   ├── DesignSystem/
│   │   ├── Colors.swift
│   │   ├── Typography.swift
│   │   ├── Components.swift
│   │   ├── HapticsAudio.swift
│   │   ├── Accessibility.swift
│   │   └── Extensions/
│   │       └── DesignSystem+SwiftUI.swift
│   ├── Utilities/
│   │   └── Logger.swift
│   └── Extensions/
│       └── View+Extensions.swift
│
└── Tests/
    ├── SwimCoachPadTests/
    └── SwimCoachPadUITests/
```

### Naming Conventions

#### Views
- **Suffix**: `View.swift`
- **Pattern**: `FeatureNameView.swift`, `FeatureNameComponentView.swift`
- **Examples**: `TrainingClockView.swift`, `BigClockView.swift`

#### ViewModels
- **Suffix**: `ViewModel.swift`
- **Pattern**: `FeatureNameViewModel.swift`
- **Examples**: `TrainingClockViewModel.swift`, `StopWatchViewModel.swift`

#### Models
- **Suffix**: `Models.swift` oder `Model.swift`
- **Pattern**: `FeatureNameModels.swift`
- **Examples**: `TrainingModels.swift`, `StopWatchModels.swift`

### Migration Strategy

#### Phase 1: Neue Struktur erstellen
```bash
# TrainingClock
mkdir -p SwimCoachPad/Features/TrainingClock/{Views,ViewModels,Models}

# StopWatch
mkdir -p SwimCoachPad/Features/StopWatch/{Views,ViewModels,Models}

# MeetMode
mkdir -p SwimCoachPad/Features/MeetMode/{Views,ViewModels,Models}

# Analysis
mkdir -p SwimCoachPad/Features/Analysis/{Views,ViewModels,Models}

# Athletes
mkdir -p SwimCoachPad/Features/Athletes/{Views,ViewModels,Models}

# Core Extensions
mkdir -p SwimCoachPad/Core/Export
mkdir -p SwimCoachPad/Core/Sync
mkdir -p SwimCoachPad/Core/DesignSystem/Extensions
```

#### Phase 2: Dateien verschieben
```bash
# TrainingClock
mv SwimCoachPad/Features/TrainingClock/TrainingClockView.swift SwimCoachPad/Features/TrainingClock/Views/
mv SwimCoachPad/Features/TrainingClock/BigClockView.swift SwimCoachPad/Features/TrainingClock/Views/
mv SwimCoachPad/Features/TrainingClock/MultiTimerView.swift SwimCoachPad/Features/TrainingClock/Views/
mv SwimCoachPad/Features/TrainingClock/TrainingControls.swift SwimCoachPad/Features/TrainingClock/Views/
mv SwimCoachPad/Features/TrainingClock/SeriesEditor.swift SwimCoachPad/Features/TrainingClock/Views/
mv SwimCoachPad/Features/TrainingClock/TrainingClockManager.swift SwimCoachPad/Features/TrainingClock/ViewModels/TrainingClockViewModel.swift

# StopWatch
mv SwimCoachPad/Features/StopWatch/StopWatchView.swift SwimCoachPad/Features/StopWatch/Views/
mv SwimCoachPad/Features/StopWatch/AthletesGridView.swift SwimCoachPad/Features/StopWatch/Views/
mv SwimCoachPad/Features/StopWatch/AnalyticsView.swift SwimCoachPad/Features/StopWatch/Views/
mv SwimCoachPad/Features/StopWatch/SessionEditorView.swift SwimCoachPad/Features/StopWatch/Views/
mv SwimCoachPad/Features/StopWatch/StopWatchManager.swift SwimCoachPad/Features/StopWatch/ViewModels/StopWatchViewModel.swift

# Analysis
mv SwimCoachPad/Features/Analysis/AnalysisView.swift SwimCoachPad/Features/Analysis/Views/
mv SwimCoachPad/Features/Analysis/ChartComponents.swift SwimCoachPad/Features/Analysis/Views/
mv SwimCoachPad/Features/Analysis/TableComponents.swift SwimCoachPad/Features/Analysis/Views/
mv SwimCoachPad/Features/Analysis/AnalysisManager.swift SwimCoachPad/Features/Analysis/ViewModels/AnalysisViewModel.swift
mv SwimCoachPad/Features/Analysis/ExportManager.swift SwimCoachPad/Core/Export/
```

#### Phase 3: Imports aktualisieren
```swift
// Alle betroffenen Dateien müssen ihre Import-Pfade aktualisieren
// Beispiel:
import SwiftUI
// Neue Imports für verschobene Dateien
```

## Benefits

### Entwickler-Erfahrung
- **Schnelle Navigation**: Entwickler finden Dateien intuitiv
- **Klare Verantwortlichkeiten**: Jede Datei hat einen definierten Zweck
- **Konsistente Struktur**: Alle Features folgen dem gleichen Muster

### Code-Qualität
- **MVVM-Erzwingung**: Views/, ViewModels/, Models/ Trennung
- **Testbarkeit**: ViewModels können isoliert getestet werden
- **Wartbarkeit**: Änderungen sind lokalisiert

### Skalierbarkeit
- **Neue Features**: Folgen automatisch der etablierten Struktur
- **Teamarbeit**: Parallele Entwicklung ohne Konflikte
- **Code-Reviews**: Klare Struktur erleichtert Reviews

## Related ADRs
- ADR-001: MVVM Architecture Pattern
- ADR-002: Repository Pattern
- ADR-003: Core Data Integration
