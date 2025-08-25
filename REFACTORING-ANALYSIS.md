# SwimCoachPad Refactoring Analysis

## 🔍 Zyklische Abhängigkeiten Analyse

### 1. **Kritische Zyklische Abhängigkeit: CoreDataStack ↔ Logger**

**Problem**: `CoreDataStack` importiert `Logger`, aber `Logger` könnte in Zukunft `CoreDataStack` benötigen.

**Betroffene Dateien**:
- `SwimCoachPad/Core/Persistence/CoreDataStack.swift`
- `SwimCoachPad/Core/Utilities/Logger.swift`

**Refactoring-Vorschlag**:
```diff
// CoreDataStack.swift
- import Foundation
+ import Foundation
+ import os.log

final class CoreDataStack: ObservableObject {
    static let shared = CoreDataStack()
    
+   // Direct logger usage instead of dependency
+   private let logger = os.Logger(subsystem: Bundle.main.bundleIdentifier ?? "SwimCoachPad", category: "CoreData")
    
    private func setupContainer() {
        container.loadPersistentStores { [weak self] _, error in
            if let error = error {
-               Logger.data.error("Failed to load Core Data stack: \(error.localizedDescription)")
+               self?.logger.error("Failed to load Core Data stack: \(error.localizedDescription)")
                fatalError("Core Data stack failed to load: \(error)")
            }
            
-           Logger.data.info("Core Data stack loaded successfully")
+           self?.logger.info("Core Data stack loaded successfully")
        }
    }
}
```

### 2. **MVVM-Verletzung: ViewModels mit UI-Logik**

**Problem**: ViewModels enthalten UI-spezifische Logik und SwiftUI-Imports.

**Betroffene Dateien**:
- `SwimCoachPad/Features/Analysis/AnalysisManager.swift`
- `SwimCoachPad/Features/StopWatch/StopWatchManager.swift`
- `SwimCoachPad/Features/TrainingClock/TrainingClockManager.swift`

**Refactoring-Vorschlag**:
```diff
// AnalysisManager.swift
- import SwiftUI
+ import Foundation
+ import Combine

@MainActor
class AnalysisManager: ObservableObject {
    @Published var selectedSession: Session?
    @Published var analysisSession: AnalysisSession?
    @Published var reportData: ReportData?
    @Published var exportConfig = ExportConfig()
    @Published var isLoading = false
-   @Published var errorMessage: String?
+   @Published var errorState: ErrorState?
    
+   struct ErrorState {
+       let message: String
+       let code: String
+       let timestamp: Date
+   }
    
    func loadAnalysisData(for session: Session) async {
        isLoading = true
-       errorMessage = nil
+       errorState = nil
        
        do {
            let analysisSession = try await createAnalysisSession(from: session)
            self.analysisSession = analysisSession
            self.reportData = try await generateReportData(from: analysisSession)
        } catch {
-           errorMessage = "Failed to load analysis data: \(error.localizedDescription)"
+           errorState = ErrorState(
+               message: "Failed to load analysis data: \(error.localizedDescription)",
+               code: "ANALYSIS_LOAD_ERROR",
+               timestamp: Date()
+           )
        }
        
        isLoading = false
    }
}
```

### 3. **Repository Pattern Verletzung: Direkte Core Data Abhängigkeiten**

**Problem**: ViewModels verwenden direkt Core Data Stack statt Repository Pattern.

**Betroffene Dateien**:
- `SwimCoachPad/Features/Athletes/AthletesView.swift`
- `SwimCoachPad/Core/Persistence/SeedDataManager.swift`

**Refactoring-Vorschlag**:
```diff
// AthletesView.swift
struct AthletesView: View {
-   private let athleteRepository = AthleteRepository()
+   @StateObject private var viewModel = AthletesViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Bar
                searchAndFilterBar
                
-               if isLoading {
+               if viewModel.isLoading {
                    loadingView
-               } else if athletes.isEmpty {
+               } else if viewModel.athletes.isEmpty {
                    emptyStateView
                } else {
                    athletesList
                }
            }
            .onAppear {
-               Task {
-                   await loadAthletes()
-               }
+               Task {
+                   await viewModel.loadAthletes()
+               }
            }
        }
    }
}

// NEW: AthletesViewModel.swift
@MainActor
final class AthletesViewModel: ObservableObject {
    @Published var athletes: [Athlete] = []
    @Published var isLoading = true
    @Published var errorMessage: String?
    
    private let athleteRepository: AthleteRepositoryProtocol
    
    init(athleteRepository: AthleteRepositoryProtocol = AthleteRepository()) {
        self.athleteRepository = athleteRepository
    }
    
    func loadAthletes() async {
        isLoading = true
        do {
            athletes = try await athleteRepository.list()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
```

### 4. **Design System Verletzung: Direkte SwiftUI-Imports in Core**

**Problem**: Core-Module importieren SwiftUI, was die Schichtenarchitektur verletzt.

**Betroffene Dateien**:
- `SwimCoachPad/Core/DesignSystem/DesignSystem.swift`
- `SwimCoachPad/Core/DesignSystem/HapticsAudio.swift`

**Refactoring-Vorschlag**:
```diff
// DesignSystem.swift
- import SwiftUI
+ import Foundation

struct DesignSystem {
    // Remove SwiftUI-specific code from core
-   static let colors = ColorSystem()
+   static let colors = ColorSystem()
    
    // Move SwiftUI extensions to separate file
}

// NEW: DesignSystem+SwiftUI.swift
import SwiftUI

extension DesignSystem {
    // SwiftUI-specific extensions
    static func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(PrimaryButtonStyle())
    }
}
```

## 🎯 MVVM-Konventionen Erzwingen

### 1. **View-Only Rules**

**Regel**: Views dürfen nur UI-Code enthalten.

**Implementierung**:
```swift
// ✅ CORRECT
struct TrainingClockView: View {
    @StateObject private var viewModel = TrainingClockViewModel()
    
    var body: some View {
        VStack {
            Text(viewModel.formattedTime)
            Button("Start") {
                viewModel.startTimer()
            }
        }
    }
}

// ❌ INCORRECT
struct TrainingClockView: View {
    @State private var timeRemaining: TimeInterval = 0
    @State private var isRunning = false
    
    var body: some View {
        VStack {
            Text(formatTime(timeRemaining)) // Business logic in View
            Button("Start") {
                isRunning.toggle() // State management in View
            }
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String { // Business logic
        // ...
    }
}
```

### 2. **ViewModel-Only Rules**

**Regel**: ViewModels dürfen keine UI-Abhängigkeiten haben.

**Implementierung**:
```swift
// ✅ CORRECT
@MainActor
final class TrainingClockViewModel: ObservableObject {
    @Published var timeRemaining: TimeInterval = 0
    @Published var isRunning = false
    
    var formattedTime: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func startTimer() {
        isRunning = true
        // Timer logic
    }
}

// ❌ INCORRECT
@MainActor
final class TrainingClockViewModel: ObservableObject {
    @Published var timeRemaining: TimeInterval = 0
    
    func startTimer() {
        // UI-specific code
        withAnimation(.easeInOut) {
            isRunning = true
        }
    }
}
```

### 3. **Repository-Only Rules**

**Regel**: Repositories sind die einzige Datenzugriffsschicht.

**Implementierung**:
```swift
// ✅ CORRECT
class AthletesViewModel: ObservableObject {
    private let athleteRepository: AthleteRepositoryProtocol
    
    init(athleteRepository: AthleteRepositoryProtocol) {
        self.athleteRepository = athleteRepository
    }
    
    func loadAthletes() async {
        do {
            athletes = try await athleteRepository.list()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// ❌ INCORRECT
class AthletesViewModel: ObservableObject {
    private let coreDataStack = CoreDataStack.shared
    
    func loadAthletes() async {
        // Direct Core Data access
        let request: NSFetchRequest<AthleteEntity> = AthleteEntity.fetchRequest()
        // ...
    }
}
```

## 🧩 Modulaufteilung Vorschlag

### Neue Struktur:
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
│   │   │   └── MultiTimerView.swift
│   │   ├── ViewModels/
│   │   │   └── TrainingClockViewModel.swift
│   │   └── Models/
│   │       └── TrainingModels.swift
│   │
│   ├── StopWatch/
│   │   ├── Views/
│   │   │   ├── StopWatchView.swift
│   │   │   ├── AthletesGridView.swift
│   │   │   └── AnalyticsView.swift
│   │   ├── ViewModels/
│   │   │   └── StopWatchViewModel.swift
│   │   └── Models/
│   │       └── StopWatchModels.swift
│   │
│   ├── MeetMode/
│   │   ├── Views/
│   │   │   ├── MeetModeView.swift
│   │   │   └── MeetModeTimingView.swift
│   │   ├── ViewModels/
│   │   │   └── MeetModeViewModel.swift
│   │   └── Models/
│   │       └── MeetModeModels.swift
│   │
│   └── Analysis/
│       ├── Views/
│       │   ├── AnalysisView.swift
│       │   ├── ChartComponents.swift
│       │   └── TableComponents.swift
│       ├── ViewModels/
│       │   └── AnalysisViewModel.swift
│       └── Models/
│           └── AnalysisModels.swift
│
├── Core/
│   ├── Models/
│   │   └── DomainModels.swift
│   ├── Persistence/
│   │   ├── CoreDataStack.swift
│   │   ├── Repositories/
│   │   └── BackupManager.swift
│   ├── Export/
│   │   ├── ExportManager.swift
│   │   ├── CSVExporter.swift
│   │   ├── JSONExporter.swift
│   │   └── PDFExporter.swift
│   ├── Sync/
│   │   ├── SyncManager.swift
│   │   └── CloudKitSync.swift
│   └── DesignSystem/
│       ├── Colors.swift
│       ├── Typography.swift
│       ├── Components.swift
│       └── Extensions/
│           └── DesignSystem+SwiftUI.swift
```

## 📋 Refactoring-Aktionsplan

### Phase 1: Dependency Cleanup
1. **Logger-Abhängigkeit entfernen**
   - CoreDataStack direkte Logger-Verwendung
   - Logger als optionales Feature

2. **SwiftUI-Imports aus Core entfernen**
   - DesignSystem+SwiftUI.swift erstellen
   - Core-Module UI-frei machen

### Phase 2: MVVM-Erzwingung
1. **ViewModels erstellen**
   - AthletesViewModel
   - TrainingClockViewModel
   - StopWatchViewModel
   - MeetModeViewModel
   - AnalysisViewModel

2. **Views refactoren**
   - Business Logic entfernen
   - @StateObject für ViewModels
   - UI-only Code

### Phase 3: Repository-Pattern
1. **Repository-Interfaces definieren**
   - Mock-Repositories für Tests
   - Dependency Injection

2. **ViewModels mit Repositories**
   - Keine direkten Core Data Zugriffe
   - Protocol-basierte Abhängigkeiten

### Phase 4: Modulaufteilung
1. **Feature-Module strukturieren**
   - Views/, ViewModels/, Models/ Unterordner
   - Klare Trennung der Verantwortlichkeiten

2. **Core-Module erweitern**
   - Export/ und Sync/ Module
   - Spezialisierte Services

## 🧪 Testbarkeit Verbessern

### Mock-Repositories
```swift
class MockAthleteRepository: AthleteRepositoryProtocol {
    var athletes: [Athlete] = []
    var shouldThrowError = false
    
    func list() async throws -> [Athlete] {
        if shouldThrowError {
            throw RepositoryError.fetchFailed
        }
        return athletes
    }
}
```

### ViewModel-Tests
```swift
class AthletesViewModelTests: XCTestCase {
    var viewModel: AthletesViewModel!
    var mockRepository: MockAthleteRepository!
    
    override func setUp() {
        mockRepository = MockAthleteRepository()
        viewModel = AthletesViewModel(athleteRepository: mockRepository)
    }
    
    func testLoadAthletesSuccess() async {
        // Given
        mockRepository.athletes = [Athlete(name: "Test", code: "T")]
        
        // When
        await viewModel.loadAthletes()
        
        // Then
        XCTAssertEqual(viewModel.athletes.count, 1)
        XCTAssertFalse(viewModel.isLoading)
    }
}
```
