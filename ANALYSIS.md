# Analysis & Reports Feature

## Overview

The Analysis & Reports feature provides comprehensive data analysis, visualization, and export capabilities for SwimCoachPad training sessions. It enables coaches to analyze athlete performance, track progress, and generate professional reports for sharing with athletes, parents, and other stakeholders.

## Key Features

### 📊 **Data Tables**
- **Session Overview**: Summary statistics and session metadata
- **Series Details**: Individual repetition data with athlete performance
- **Athlete Performance**: Comparative analysis across athletes
- **Splits Analysis**: Detailed split time analysis and variance

### 📈 **Interactive Charts**
- **Pace Line Charts**: Visualize pace progression over repetitions
- **Split Variance Boxplots**: Analyze consistency and variability
- **Performance Heatmaps**: Color-coded performance visualization

### 📤 **Export Functionality**
- **CSV Export**: Structured data for spreadsheet analysis
- **JSON Export**: Programmatic data access
- **PDF Export**: Professional reports with branding options
- **ShareSheet Integration**: Native iOS sharing capabilities

### 🎨 **Design System Integration**
- Consistent with app-wide design language
- Light and dark mode support
- Accessibility features
- Responsive layout for iPad

## Architecture

### Models

#### Analysis Models (`AnalysisModels.swift`)
```swift
struct AnalysisSession {
    let session: Session
    let series: [AnalysisSeries]
    let athletes: [Athlete]
    // ... additional properties
}

struct AnalysisSeries {
    let series: Series
    let results: [AnalysisResult]
    let targetPace: TimeInterval?
    // ... additional properties
}

struct AnalysisResult {
    let repResult: RepResult
    let athleteReps: [AnalysisAthleteRep]
    // ... additional properties
}
```

#### Chart Data Models
```swift
struct PaceChartData {
    let athlete: Athlete
    let repIndex: Int
    let pace: Double
    let targetPace: Double?
    let date: Date
}

struct SplitVarianceData {
    let athlete: Athlete
    let splits: [TimeInterval]
    let mean: Double
    let standardDeviation: Double
    // ... statistical properties
}

struct HeatmapData {
    let athlete: Athlete
    let repIndex: Int
    let performance: Double
    let color: Color
}
```

### Managers

#### AnalysisManager
- **Purpose**: Core data processing and analysis
- **Responsibilities**:
  - Load and process session data
  - Generate tables and charts
  - Calculate statistics and metrics
  - Handle data transformations

#### ExportManager
- **Purpose**: Export functionality and file management
- **Responsibilities**:
  - Generate CSV, JSON, and PDF exports
  - Handle file creation and storage
  - Manage export progress and errors
  - Integrate with ShareSheet

### Views

#### Main Views
- **AnalysisView**: Main orchestrator view
- **ChartComponents**: Reusable chart implementations
- **TableComponents**: Data table presentations
- **ExportManager**: Export functionality

#### Supporting Views
- **ExportSettingsView**: Export configuration
- **ShareSheet**: Native iOS sharing
- **Loading/Error States**: User feedback

## Usage Guide

### Accessing Analysis

1. **Navigate to Analysis**: From the main dashboard, tap the "Analysis" card
2. **Select Session**: Choose a training session to analyze
3. **View Data**: Explore tables, charts, and summary information
4. **Export**: Generate and share reports

### Tab Navigation

#### Summary Tab
- Session overview statistics
- Key performance metrics
- Quick insights and highlights

#### Tables Tab
- Detailed data tables
- Sortable and filterable data
- Export-ready information

#### Charts Tab
- Interactive visualizations
- Performance trends
- Comparative analysis

#### Export Tab
- Export configuration
- Format selection
- Progress tracking

### Export Options

#### CSV Export
- **Use Case**: Spreadsheet analysis, data processing
- **Features**: UTF-8 encoding, proper escaping, structured format
- **Content**: All tables and summary data

#### JSON Export
- **Use Case**: API integration, custom analysis
- **Features**: Structured data, metadata included
- **Content**: Complete analysis session data

#### PDF Export
- **Use Case**: Professional reports, sharing with stakeholders
- **Features**: Branding options, formatted layout, charts included
- **Content**: Summary, tables, and visualizations

## Technical Implementation

### Data Processing

#### Statistical Calculations
```swift
// Standard Deviation
private func calculateStandardDeviation(values: [Double]) -> Double {
    guard values.count > 1 else { return 0 }
    let mean = values.reduce(0, +) / Double(values.count)
    let squaredDifferences = values.map { pow($0 - mean, 2) }
    let variance = squaredDifferences.reduce(0, +) / Double(values.count)
    return sqrt(variance)
}

// Consistency Score
private func calculateConsistency(times: [Double]) -> Double {
    guard times.count > 1 else { return 1.0 }
    let stdDev = calculateStandardDeviation(values: times)
    let mean = times.reduce(0, +) / Double(times.count)
    let coefficientOfVariation = stdDev / mean
    return max(0, 1 - coefficientOfVariation)
}
```

#### Performance Scoring
```swift
private func calculatePerformanceScore(athleteRep: AnalysisAthleteRep, targetPace: TimeInterval?) -> Double {
    guard let targetPace = targetPace else { return 0.5 }
    let paceDifference = abs(athleteRep.pace - targetPace)
    let maxDifference = targetPace * 0.5 // 50% tolerance
    return max(0, 1 - (paceDifference / maxDifference))
}
```

### Chart Implementation

#### SwiftUI Charts (iOS 16+)
```swift
if #available(iOS 16.0, *) {
    Chart(data) { item in
        LineMark(
            x: .value("Repetition", item.repIndex + 1),
            y: .value("Pace", item.pace)
        )
        .foregroundStyle(by: .value("Athlete", item.athlete.code))
        
        if let targetPace = item.targetPace {
            RuleMark(y: .value("Target", targetPace))
                .foregroundStyle(.warning)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
        }
    }
}
```

#### Fallback Implementation
- Custom chart implementations for iOS 15
- Graceful degradation
- Consistent user experience

### Export Implementation

#### PDF Generation
```swift
private func generatePDFData(reportData: ReportData) async throws -> Data {
    let format = UIGraphicsPDFRendererFormat()
    let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4
    let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
    
    return renderer.pdfData { context in
        context.beginPage()
        // Draw content...
    }
}
```

#### File Management
```swift
private func saveFile(content: String, extension fileExtension: String) throws -> URL {
    let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let fileName = "swim_analysis_\(Date().timeIntervalSince1970).\(fileExtension)"
    let fileURL = documentsPath.appendingPathComponent(fileName)
    
    try content.write(to: fileURL, atomically: true, encoding: .utf8)
    return fileURL
}
```

## Configuration Options

### Export Configuration
```swift
struct ExportConfig {
    var includeLogo: Bool
    var clubName: String
    var includeDate: Bool
    var includePool: Bool
    var includeNotes: Bool
    var format: ExportFormat
    var encoding: String
}
```

### Chart Configuration
- **Pace Line Charts**: Target pace visualization, athlete grouping
- **Boxplots**: Statistical outliers, quartile display
- **Heatmaps**: Color schemes, performance thresholds

## Performance Considerations

### Data Processing
- **Async Operations**: Non-blocking data processing
- **Memory Management**: Efficient data structures
- **Caching**: Reuse processed data when possible

### UI Performance
- **Lazy Loading**: Load data on demand
- **View Recycling**: Efficient list rendering
- **Background Processing**: Move heavy calculations off main thread

### Export Performance
- **Progress Tracking**: Real-time export progress
- **Background Generation**: Non-blocking export
- **File Size Optimization**: Efficient data formats

## Testing Strategy

### Unit Tests
- **Data Processing**: Statistical calculations, data transformations
- **Export Functionality**: File generation, format validation
- **Error Handling**: Edge cases, invalid data

### Snapshot Tests
- **UI Consistency**: Light and dark mode layouts
- **Component Testing**: Individual view components
- **Cross-Device**: iPad-specific layouts

### Performance Tests
- **Large Datasets**: Handle many athletes and repetitions
- **Export Performance**: Timely file generation
- **Memory Usage**: Efficient resource utilization

## Accessibility Features

### VoiceOver Support
- **Descriptive Labels**: Clear data descriptions
- **Navigation**: Logical tab order
- **Status Updates**: Export progress announcements

### Dynamic Type
- **Scalable Text**: Support for accessibility text sizes
- **Layout Adaptation**: Responsive to text size changes

### High Contrast
- **Color Independence**: Information not conveyed by color alone
- **Contrast Ratios**: Meet accessibility guidelines

## Future Enhancements

### Advanced Analytics
- **Trend Analysis**: Long-term performance tracking
- **Predictive Modeling**: Performance forecasting
- **Comparative Analysis**: Cross-session comparisons

### Enhanced Visualizations
- **Interactive Charts**: Zoom, pan, filter capabilities
- **Custom Dashboards**: User-configurable layouts
- **Real-time Updates**: Live data integration

### Export Enhancements
- **Custom Templates**: User-defined report layouts
- **Batch Export**: Multiple session export
- **Cloud Integration**: Direct cloud storage upload

### Integration Features
- **API Export**: RESTful data access
- **Third-party Integration**: External analysis tools
- **Data Synchronization**: Cross-device data sync

## Troubleshooting

### Common Issues

#### Export Failures
- **Check Permissions**: Ensure file system access
- **Verify Data**: Confirm analysis data is available
- **Check Format**: Validate export format selection

#### Performance Issues
- **Data Size**: Large datasets may require optimization
- **Memory Usage**: Monitor device memory availability
- **Background Processing**: Ensure non-blocking operations

#### Chart Display Issues
- **iOS Version**: Charts require iOS 16+ for full functionality
- **Data Validation**: Ensure chart data is properly formatted
- **Layout Constraints**: Check view size and constraints

### Debug Information
- **Logging**: Comprehensive error logging
- **Progress Tracking**: Export progress monitoring
- **Error Messages**: User-friendly error descriptions

## API Reference

### AnalysisManager
```swift
class AnalysisManager: ObservableObject {
    @Published var selectedSession: Session?
    @Published var analysisSession: AnalysisSession?
    @Published var reportData: ReportData?
    @Published var isLoading: Bool
    @Published var errorMessage: String?
    
    func loadAnalysisData(for session: Session) async
}
```

### ExportManager
```swift
class ExportManager: ObservableObject {
    @Published var isExporting: Bool
    @Published var exportProgress: Double
    @Published var errorMessage: String?
    
    func exportReport() async throws -> URL
}
```

### Chart Components
```swift
struct PaceLineChart: View {
    let data: [PaceChartData]
    let title: String
}

struct SplitVarianceBoxplot: View {
    let data: [SplitVarianceData]
    let title: String
}

struct PerformanceHeatmap: View {
    let data: [HeatmapData]
    let title: String
}
```

### Table Components
```swift
struct AnalysisTable: View {
    let table: ReportTable
}

struct CompactTable: View {
    let table: ReportTable
}

struct SummaryCard: View {
    let summary: ReportSummary
}
```

## Conclusion

The Analysis & Reports feature provides a comprehensive solution for swim training data analysis and reporting. With its modular architecture, extensive customization options, and robust export capabilities, it serves as a powerful tool for coaches to track athlete progress and share insights with stakeholders.

The implementation prioritizes performance, accessibility, and user experience while maintaining flexibility for future enhancements and integrations.
