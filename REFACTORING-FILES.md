# Refactoring: Betroffene Dateien und Diffs

## 🔧 Phase 1: Dependency Cleanup

### 1. CoreDataStack.swift
**Datei**: `SwimCoachPad/Core/Persistence/CoreDataStack.swift`

**Problem**: Importiert Logger, verursacht zyklische Abhängigkeit

**Diff**:
```diff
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

### 2. DesignSystem.swift
**Datei**: `SwimCoachPad/Core/DesignSystem/DesignSystem.swift`

**Problem**: Importiert SwiftUI in Core-Modul

**Diff**:
```diff
- import SwiftUI
+ import Foundation

struct DesignSystem {
    // Remove SwiftUI-specific code from core
    static let colors = ColorSystem()
    static let typography = TypographySystem()
    static let components = ComponentLibrary()
    static let feedback = FeedbackSystem()
    static let accessibility = AccessibilitySystem()
}
```

**Neue Datei**: `SwimCoachPad/Core/DesignSystem/DesignSystem+SwiftUI.swift`
```swift
import SwiftUI

extension DesignSystem {
    // SwiftUI-specific extensions
    static func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(PrimaryButtonStyle())
    }
    
    static func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}
```

### 3. HapticsAudio.swift
**Datei**: `SwimCoachPad/Core/DesignSystem/HapticsAudio.swift`

**Problem**: Importiert SwiftUI in Core-Modul

**Diff**:
```diff
import Foundation
import AVFoundation
import UIKit
- import SwiftUI

final class HapticsAudioManager: ObservableObject {
    // Remove SwiftUI-specific code
-   @Published var isAudioEnabled = true
+   var isAudioEnabled = true
    
    // Keep UIKit and Foundation code
}
```

## 🔧 Phase 2: MVVM-Erzwingung

### 4. AnalysisManager.swift
**Datei**: `SwimCoachPad/Features/Analysis/AnalysisManager.swift`

**Problem**: Importiert SwiftUI, enthält UI-Logik

**Diff**:
```diff
import Foundation
- import SwiftUI
import Combine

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

### 5. AthletesView.swift
**Datei**: `SwimCoachPad/Features/Athletes/AthletesView.swift`

**Problem**: Direkte Repository-Verwendung, Business Logic in View

**Diff**:
```diff
struct AthletesView: View {
-   private let athleteRepository = AthleteRepository()
-   @State private var athletes: [Athlete] = []
-   @State private var isLoading = true
+   @StateObject private var viewModel = AthletesViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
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
    
-   private func loadAthletes() async {
-       isLoading = true
-       do {
-           athletes = try await athleteRepository.list()
-       } catch {
-           // Handle error
-       }
-       isLoading = false
-   }
}
```

**Neue Datei**: `SwimCoachPad/Features/Athletes/AthletesViewModel.swift`
```swift
import Foundation
import Combine

@MainActor
final class AthletesViewModel: ObservableObject {
    @Published var athletes: [Athlete] = []
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedLaneGroup: String?
    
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
    
    func searchAthletes() async {
        guard !searchText.isEmpty else {
            await loadAthletes()
            return
        }
        
        do {
            athletes = try await athleteRepository.searchByName(searchText)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func filterByLaneGroup(_ laneGroup: String?) async {
        selectedLaneGroup = laneGroup
        guard let laneGroup = laneGroup else {
            await loadAthletes()
            return
        }
        
        do {
            athletes = try await athleteRepository.findByLaneGroup(laneGroup)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

### 6. StopWatchManager.swift
**Datei**: `SwimCoachPad/Features/StopWatch/StopWatchManager.swift`

**Problem**: Importiert SwiftUI, enthält UI-Logik

**Diff**:
```diff
import Foundation
import Combine
- import SwiftUI

@MainActor
final class StopWatchManager: ObservableObject {
    @Published var currentSession: StopWatchSession?
    @Published var state = StopWatchState()
    @Published var config = StopWatchConfig()
    @Published var analytics: [AthleteAnalytics] = []
    @Published var heatmapData: [HeatmapData] = []
    
    private var timer: Timer?
    private var hapticsManager = HapticsAudioManager.shared
    private var cancellables = Set<AnyCancellable>()
    private var undoTimer: Timer?
    
    // Remove UI-specific computed properties
-   var formattedCurrentTime: String {
-       let minutes = Int(state.currentTime) / 60
-       let seconds = Int(state.currentTime) % 60
-       let hundredths = Int((state.currentTime.truncatingRemainder(dividingBy: 1)) * 100)
-       return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
-   }
    
    // Keep business logic
    var activeAthletes: [StopWatchAthlete] {
        return currentSession?.athletes.filter { $0.isActive } ?? []
    }
}
```

### 7. TrainingClockManager.swift
**Datei**: `SwimCoachPad/Features/TrainingClock/TrainingClockManager.swift`

**Problem**: Importiert SwiftUI, enthält UI-Logik

**Diff**:
```diff
import Foundation
import Combine
- import SwiftUI

@MainActor
final class TrainingClockManager: ObservableObject {
    @Published var currentSession: TrainingSession?
    @Published var trainingState: TrainingState = .idle
    @Published var currentPhase: TimerPhase = .work
    @Published var currentColor: TimerColor = .green
    @Published var timeRemaining: TimeInterval = 0
    @Published var totalElapsed: TimeInterval = 0
    @Published var currentGroupIndex: Int = 0
    @Published var currentSeriesIndex: Int = 0
    @Published var currentRepeatIndex: Int = 0
    @Published var events: [TimerEvent] = []
    @Published var config = TrainingConfig()
    
    // Remove UI-specific computed properties
-   var formattedTimeRemaining: String {
-       let minutes = Int(timeRemaining) / 60
-       let seconds = Int(timeRemaining) % 60
-       return String(format: "%02d:%02d", minutes, seconds)
-   }
    
    // Keep business logic
    var currentSeries: TrainingSeries? {
        guard let session = currentSession,
              currentSeriesIndex < session.series.count else { return nil }
        return session.series[currentSeriesIndex]
    }
}
```

## 🔧 Phase 3: Repository-Pattern

### 8. SeedDataManager.swift
**Datei**: `SwimCoachPad/Core/Persistence/SeedDataManager.swift`

**Problem**: Direkte Core Data Verwendung

**Diff**:
```diff
import Foundation
- import CoreData

final class SeedDataManager {
    static let shared = SeedDataManager()
    
-   private let coreDataStack: CoreDataStack
+   private let athleteRepository: AthleteRepositoryProtocol
+   private let sessionRepository: SessionRepositoryProtocol
+   private let seriesRepository: SeriesRepositoryProtocol
+   private let repResultRepository: RepResultRepositoryProtocol
+   private let athleteRepRepository: AthleteRepRepositoryProtocol
+   private let meetRepository: MeetRepositoryProtocol
+   private let raceRepository: RaceRepositoryProtocol
    
-   private init(coreDataStack: CoreDataStack = CoreDataStack.shared) {
-       self.coreDataStack = coreDataStack
+   private init(
+       athleteRepository: AthleteRepositoryProtocol = AthleteRepository(),
+       sessionRepository: SessionRepositoryProtocol = SessionRepository(),
+       seriesRepository: SeriesRepositoryProtocol = SeriesRepository(),
+       repResultRepository: RepResultRepositoryProtocol = RepResultRepository(),
+       athleteRepRepository: AthleteRepRepositoryProtocol = AthleteRepRepository(),
+       meetRepository: MeetRepositoryProtocol = MeetRepository(),
+       raceRepository: RaceRepositoryProtocol = RaceRepository()
+   ) {
+       self.athleteRepository = athleteRepository
+       self.sessionRepository = sessionRepository
+       self.seriesRepository = seriesRepository
+       self.repResultRepository = repResultRepository
+       self.athleteRepRepository = athleteRepRepository
+       self.meetRepository = meetRepository
+       self.raceRepository = raceRepository
    }
    
    func hasSeedData() async throws -> Bool {
-       let athleteRepo = AthleteRepository()
-       let athletes = try await athleteRepo.list()
+       let athletes = try await athleteRepository.list()
        return athletes.count > 0
    }
    
    func createSeedData() async throws {
-       Logger.data.info("Creating comprehensive seed data...")
+       // Use direct logger or remove logging
        
        // Create Athletes first
        let athletes = try await createSeedAthletes()
        
        // Create Sessions
        let sessions = try await createSeedSessions()
        
        // Create Series for each session
        let allSeries = try await createSeedSeries(for: sessions)
        
        // Create RepResults for some series
        let repResults = try await createSeedRepResults(for: allSeries)
        
        // Create AthleteReps for some results
        let athleteReps = try await createSeedAthleteReps(for: repResults, athletes: athletes)
        
        // Create Meets and Races
        let meets = try await createSeedMeets()
        let races = try await createSeedRaces(for: meets, athletes: athletes)
        
-       Logger.data.info("Seed data created successfully")
+       // Use direct logger or remove logging
    }
    
    private func createSeedAthletes() async throws -> [Athlete] {
        var athletes: [Athlete] = []
        
        for (name, code, laneGroup, year, notes) in athleteData {
            let athlete = Athlete(
                name: name,
                code: code,
                laneGroup: laneGroup,
                year: year,
                notes: notes
            )
-           let savedAthlete = try await athleteRepository.create(athlete)
+           let savedAthlete = try await athleteRepository.create(athlete)
            athletes.append(savedAthlete)
        }
        
        return athletes
    }
}
```

## 🔧 Phase 4: Modulaufteilung

### 9. Neue Verzeichnisstruktur erstellen

**Neue Ordner**:
```
SwimCoachPad/Features/TrainingClock/Views/
SwimCoachPad/Features/TrainingClock/ViewModels/
SwimCoachPad/Features/TrainingClock/Models/

SwimCoachPad/Features/StopWatch/Views/
SwimCoachPad/Features/StopWatch/ViewModels/
SwimCoachPad/Features/StopWatch/Models/

SwimCoachPad/Features/MeetMode/Views/
SwimCoachPad/Features/MeetMode/ViewModels/
SwimCoachPad/Features/MeetMode/Models/

SwimCoachPad/Features/Analysis/Views/
SwimCoachPad/Features/Analysis/ViewModels/
SwimCoachPad/Features/Analysis/Models/

SwimCoachPad/Core/Export/
SwimCoachPad/Core/Sync/
```

### 10. Dateien verschieben

**Verschiebungen**:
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

# MeetMode
mv SwimCoachPad/Features/MeetMode/MeetModeView.swift SwimCoachPad/Features/MeetMode/Views/
mv SwimCoachPad/Features/MeetMode/MeetModeTimingView.swift SwimCoachPad/Features/MeetMode/Views/
mv SwimCoachPad/Features/MeetMode/MeetModeEditors.swift SwimCoachPad/Features/MeetMode/Views/
mv SwimCoachPad/Features/MeetMode/MeetModeManager.swift SwimCoachPad/Features/MeetMode/ViewModels/MeetModeViewModel.swift

# Analysis
mv SwimCoachPad/Features/Analysis/AnalysisView.swift SwimCoachPad/Features/Analysis/Views/
mv SwimCoachPad/Features/Analysis/ChartComponents.swift SwimCoachPad/Features/Analysis/Views/
mv SwimCoachPad/Features/Analysis/TableComponents.swift SwimCoachPad/Features/Analysis/Views/
mv SwimCoachPad/Features/Analysis/AnalysisManager.swift SwimCoachPad/Features/Analysis/ViewModels/AnalysisViewModel.swift
mv SwimCoachPad/Features/Analysis/ExportManager.swift SwimCoachPad/Core/Export/

# Athletes
mv SwimCoachPad/Features/Athletes/AthletesView.swift SwimCoachPad/Features/Athletes/Views/
mv SwimCoachPad/Features/Athletes/AddAthleteView.swift SwimCoachPad/Features/Athletes/Views/
```

## 📋 Zusammenfassung der Änderungen

### Dateien mit kritischen Änderungen:
1. `CoreDataStack.swift` - Logger-Abhängigkeit entfernen
2. `DesignSystem.swift` - SwiftUI-Import entfernen
3. `DesignSystem+SwiftUI.swift` - Neue Datei für SwiftUI-Extensions
4. `HapticsAudio.swift` - SwiftUI-Import entfernen
5. `AnalysisManager.swift` - UI-Logik entfernen, ErrorState einführen
6. `AthletesView.swift` - ViewModel-Pattern implementieren
7. `AthletesViewModel.swift` - Neue Datei für ViewModel
8. `StopWatchManager.swift` - UI-Logik entfernen
9. `TrainingClockManager.swift` - UI-Logik entfernen
10. `SeedDataManager.swift` - Repository-Pattern implementieren

### Neue Dateien:
1. `AthletesViewModel.swift`
2. `DesignSystem+SwiftUI.swift`
3. Alle ViewModels in entsprechenden ViewModels/ Ordnern
4. Export/ und Sync/ Module

### Verzeichnisstruktur:
- Features/ mit Views/, ViewModels/, Models/ Unterordnern
- Core/ mit Export/ und Sync/ Modulen
- Klare Trennung zwischen UI und Business Logic
