# SwimCoachPad Architecture Documentation

## 🏗️ Overview

SwimCoachPad ist eine professionelle iPad-App für Schwimmtrainer, die auf SwiftUI und MVVM-Architektur basiert. Die App bietet drei Hauptfunktionen: TrainingClock (Intervalluhr), StopWatch (Zeitnahme) und MeetMode (Wettkampf).

## 📊 Schichtenmodell (Layered Architecture)

```
┌─────────────────────────────────────────────────────────────┐
│                        UI Layer                             │
├─────────────────────────────────────────────────────────────┤
│  • SwiftUI Views (ContentView, TrainingClockView, etc.)     │
│  • View Modifiers & Extensions                              │
│  • Design System Components                                 │
│  • Accessibility Support                                    │
└─────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────┐
│                    Domain Layer                             │
├─────────────────────────────────────────────────────────────┤
│  • ViewModels (TrainingClockManager, StopWatchManager)     │
│  • Business Logic & State Management                       │
│  • Domain Models (Athlete, Session, Series, etc.)          │
│  • Use Cases & Business Rules                              │
└─────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────┐
│                     Data Layer                              │
├─────────────────────────────────────────────────────────────┤
│  • Repositories (AthleteRepository, SessionRepository)     │
│  • Core Data Stack & Entities                              │
│  • Backup Manager & JSON Export                            │
│  • External Services & APIs                                │
└─────────────────────────────────────────────────────────────┘
```

## 🧩 Moduldiagramm

```
SwimCoachPad/
├── App/
│   ├── SwimCoachPadApp.swift          # App Entry Point
│   └── ContentView.swift              # Main Dashboard
│
├── Features/
│   ├── TrainingClock/                 # 🏊‍♂️ Intervalluhr
│   │   ├── TrainingClockView.swift
│   │   ├── TrainingClockManager.swift
│   │   ├── BigClockView.swift
│   │   ├── MultiTimerView.swift
│   │   ├── TrainingControls.swift
│   │   └── SeriesEditor.swift
│   │
│   ├── StopWatch/                     # ⏱️ Zeitnahme
│   │   ├── StopWatchView.swift
│   │   ├── StopWatchManager.swift
│   │   ├── AthletesGridView.swift
│   │   ├── AnalyticsView.swift
│   │   └── SessionEditorView.swift
│   │
│   ├── MeetMode/                      # 🏆 Wettkampf
│   │   ├── MeetModeView.swift
│   │   ├── MeetModeManager.swift
│   │   ├── MeetModeTimingView.swift
│   │   └── MeetModeEditors.swift
│   │
│   ├── Analysis/                      # 📊 Analyse & Reports
│   │   ├── AnalysisView.swift
│   │   ├── AnalysisManager.swift
│   │   ├── ChartComponents.swift
│   │   ├── TableComponents.swift
│   │   └── ExportManager.swift
│   │
│   ├── Athletes/                      # 👥 Athletenverwaltung
│   │   ├── AthletesView.swift
│   │   └── AddAthleteView.swift
│   │
│   ├── DesignSystem/                  # 🎨 Design System
│   │   ├── DesignSystemShowcaseView.swift
│   │   └── Components.swift
│   │
│   └── Timer/                         # ⏰ Allgemeiner Timer
│       ├── TimerView.swift
│       └── TimerManager.swift
│
├── Core/
│   ├── Models/                        # 📋 Domain Models
│   │   ├── DomainModels.swift
│   │   ├── TrainingModels.swift
│   │   ├── StopWatchModels.swift
│   │   ├── MeetModeModels.swift
│   │   └── AnalysisModels.swift
│   │
│   ├── Persistence/                   # 💾 Datenpersistierung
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
│   │
│   ├── DesignSystem/                  # 🎨 Design System Core
│   │   ├── Colors.swift
│   │   ├── Typography.swift
│   │   ├── Components.swift
│   │   ├── HapticsAudio.swift
│   │   └── Accessibility.swift
│   │
│   ├── Utilities/                     # 🔧 Utilities
│   │   └── Logger.swift
│   │
│   └── Extensions/                    # 🔌 Swift Extensions
│       └── View+Extensions.swift
│
└── Tests/
    ├── SwimCoachPadTests/             # 🧪 Unit Tests
    └── SwimCoachPadUITests/           # 🧪 UI Tests
```

## 🔄 Datenfluss

```
User Action → View → ViewModel → Repository → Core Data
     ↑                                    ↓
     └────────────── UI Update ←──────────┘
```

## 🎯 MVVM-Implementierung

### View Layer
- **Verantwortlichkeiten**: UI-Darstellung, User Input Handling
- **Keine Business Logic**: Views enthalten nur UI-Code
- **Reactive Updates**: Automatische UI-Updates durch @Published Properties

### ViewModel Layer
- **Verantwortlichkeiten**: Business Logic, State Management, Data Transformation
- **Keine UI-Abhängigkeiten**: ViewModels kennen keine SwiftUI-Komponenten
- **ObservableObject**: @Published Properties für UI-Bindings

### Data Layer
- **Verantwortlichkeiten**: Datenpersistierung, External Services
- **Repository Pattern**: Abstraktion der Datenzugriffe
- **Protocol-based**: Dependency Injection für Testbarkeit

## 🔗 Abhängigkeiten

### Positive Abhängigkeiten (Top-Down)
- UI → Domain → Data
- Features → Core
- ViewModels → Repositories

### Vermiedene Abhängigkeiten
- ❌ Data → Domain → UI
- ❌ ViewModels → Views
- ❌ Repositories → ViewModels

## 🧪 Testbarkeit

### Unit Tests
- **ViewModels**: Isolierte Business Logic Tests
- **Repositories**: Mock Core Data für schnelle Tests
- **Domain Models**: Pure Function Tests

### UI Tests
- **Integration Tests**: End-to-End Workflows
- **Accessibility Tests**: VoiceOver & Dynamic Type
- **Performance Tests**: Large Data Sets

## 📈 Skalierbarkeit

### Horizontale Skalierung
- **Feature Modules**: Unabhängige Entwicklung
- **Repository Pattern**: Einfache Datenquellen-Erweiterung
- **Design System**: Konsistente UI-Entwicklung

### Vertikale Skalierung
- **Core Data**: Optimierte Datenbank-Performance
- **Background Processing**: Async/await für UI-Responsivität
- **Memory Management**: Weak References & Proper Cleanup

## 🔒 Sicherheit & Datenschutz

### Datenverschlüsselung
- **Core Data Encryption**: Automatische Verschlüsselung
- **Backup Security**: Sichere JSON-Exporte
- **Access Control**: App-Lock mit Face/Touch ID

### Datenschutz
- **Lokale Speicherung**: Keine Cloud-Abhängigkeiten
- **Pseudonymisierung**: Athleten-Kürzel statt Namen
- **GDPR Compliance**: Datenlöschung & Export

## 🚀 Performance-Optimierungen

### UI Performance
- **LazyVGrid**: Effiziente Grid-Darstellung
- **View Recycling**: Minimale Memory-Usage
- **Background Rendering**: Smooth Animations

### Data Performance
- **Batch Operations**: Effiziente Core Data Updates
- **Background Contexts**: Non-blocking UI
- **Caching**: Intelligente Daten-Caches

## 📱 Platform-Spezifika

### iPadOS Optimierungen
- **Large Screens**: Optimierte Layouts für iPad
- **Multitasking**: Split View & Slide Over Support
- **Apple Pencil**: Precision Input Support

### Accessibility
- **VoiceOver**: Vollständige Screen Reader Support
- **Dynamic Type**: Skalierbare Schriftgrößen
- **High Contrast**: Verbesserte Sichtbarkeit
