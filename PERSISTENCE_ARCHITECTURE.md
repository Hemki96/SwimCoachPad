# SwimCoachPad Persistence Architecture

## Overview

This document describes the comprehensive persistence layer implementation for SwimCoachPad, featuring Core Data integration, protocol-based repositories, JSON backup functionality, and comprehensive testing.

## 🏗️ Architecture Components

### 1. Domain Models

**Location**: `SwimCoachPad/Core/Models/DomainModels.swift`

Pure Swift structs representing business entities:

- **Athlete**: Swimmer information with ID, name, code, lane group, year, notes
- **Session**: Training session with date, location, pool length, notes
- **Series**: Exercise sets within sessions with repeats, intervals, target pace
- **RepResult**: Individual repetition timing data
- **AthleteRep**: Athlete-specific performance data with splits
- **Meet**: Competition events with date, location, pool specs
- **Race**: Individual race entries with timing and splits

**Key Features**:
- UUID-based identification
- Codable compliance for JSON serialization
- Comprehensive formatted output helpers
- Immutable value types for thread safety

### 2. Core Data Stack

**Location**: `SwimCoachPad/Core/Persistence/CoreDataStack.swift`

**Features**:
- Singleton pattern with shared instance
- Automatic change merging
- Background context support
- Batch operations for performance
- Development helpers (debug mode)

**Data Model**: `SwimCoachPad.xcdatamodeld`
- 7 entities with proper relationships
- Cascade delete rules
- Optimized indexes and constraints
- Array support for splits data

### 3. Repository Pattern

**Base Protocol**: `BaseRepository`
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

**Implementations**:
- `AthleteRepository`: Find by code, lane group, year
- `SessionRepository`: Date range queries, location search, recent sessions
- `SeriesRepository`: Session-based queries, reordering support
- `RepResultRepository`: Series-based and date range queries
- `AthleteRepRepository`: Performance analysis, best times
- `MeetRepository`: Competition management, upcoming events
- `RaceRepository`: Event-based and athlete-specific queries

### 4. JSON Backup System

**Location**: `SwimCoachPad/Core/Persistence/BackupManager.swift`

**Features**:
- Session-specific backups (`session-YYYYMMDD.json`)
- Full database backups with timestamps
- Multiple merge strategies (replace, merge, addOnly)
- Automatic `/Backups/` directory management
- Round-trip data integrity validation

**Backup Structure**:
```swift
struct BackupData: Codable {
    let version: String
    let createdAt: Date
    let athletes: [Athlete]
    let sessions: [Session]
    let series: [Series]
    let repResults: [RepResult]
    let athleteReps: [AthleteRep]
    let meets: [Meet]
    let races: [Race]
}
```

### 5. Seed Data Management

**Location**: `SwimCoachPad/Core/Persistence/SeedDataManager.swift`

**Generated Data**:
- 10 realistic athletes with lane groups and birth years
- Training session with 4 series (warm-up, main sets, cool-down)
- Representative repetition results with timing variations
- Athlete performance data with splits
- Upcoming competition with multiple events

## 🧪 Testing Strategy

**Location**: `SwimCoachPad/Tests/PersistenceTests.swift`

### Test Coverage

1. **CRUD Operations**
   - Create, Read, Update, Delete for all entities
   - Relationship integrity validation
   - Error handling for non-existent entities

2. **Repository-Specific Features**
   - Custom query methods (findByCode, findByLaneGroup, etc.)
   - Complex relationship queries
   - Series reordering functionality

3. **JSON Backup Round-Trip**
   - Full backup creation and restoration
   - Data integrity validation
   - Merge strategy testing
   - Performance with large datasets

4. **Performance Testing**
   - Bulk insert operations (100+ entities)
   - Query performance validation
   - Memory usage monitoring

### Test Infrastructure
- In-memory Core Data stack for isolation
- Async/await testing patterns
- XCTestExpectation for performance measurements
- Comprehensive error scenario coverage

## 📱 UI Integration

### Athletes Management View
**Location**: `SwimCoachPad/Features/Athletes/AthletesView.swift`

- SwiftUI interface demonstrating repository usage
- CRUD operations with error handling
- Loading states and empty state management
- Form validation and data entry

### Dashboard Integration
- Navigation links to functional modules
- Core Data environment injection
- Automatic seed data creation in debug builds

## 🔧 Development Setup

### Automatic Initialization
The app automatically:
1. Initializes Core Data stack
2. Injects environment objects
3. Creates seed data in debug builds
4. Logs database location for debugging

### Debug Features
- Database location logging
- Seed data generation
- Data clearing capabilities
- Comprehensive logging integration

## 📊 Performance Characteristics

### Optimizations
- Background context for heavy operations
- Batch operations for bulk changes
- Efficient relationship loading
- Memory-conscious array transformations

### Monitoring
- Comprehensive logging throughout the stack
- Performance test suite
- Memory usage validation
- Database size tracking

## 🚀 Usage Examples

### Creating Athletes
```swift
let athleteRepo = AthleteRepository()
let athlete = Athlete(name: "Emma Thompson", code: "ET001", laneGroup: "Advanced")
let created = try await athleteRepo.create(athlete)
```

### Session Backup
```swift
let backupManager = BackupManager.shared
let backupURL = try await backupManager.createSessionBackup(sessionId: sessionId)
```

### Complex Queries
```swift
let athleteRepRepo = AthleteRepRepository()
let bestTimes = try await athleteRepRepo.getBestTimes(athleteId: athleteId, limit: 10)
```

## 🔒 Data Integrity

### Validation
- UUID-based entity identification
- Required field validation
- Relationship integrity constraints
- JSON schema validation

### Error Handling
- Typed error enums
- Comprehensive error messages
- Graceful degradation strategies
- User-friendly error presentation

## 📈 Scalability Considerations

### Database Design
- Efficient indexes on commonly queried fields
- Proper cascade delete relationships
- Optimized data types for storage
- Support for large datasets

### Performance
- Lazy loading of relationships
- Background processing for heavy operations
- Memory-efficient batch operations
- Query optimization strategies

---

This persistence architecture provides a robust, scalable foundation for SwimCoachPad's data management needs, with comprehensive testing, backup capabilities, and professional development practices.
