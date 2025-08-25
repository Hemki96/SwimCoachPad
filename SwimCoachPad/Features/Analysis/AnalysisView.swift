import SwiftUI

struct AnalysisView: View {
    @StateObject private var analysisManager = AnalysisManager()
    @StateObject private var exportManager: ExportManager
    @State private var selectedTab = "Summary"
    @State private var showingExportSheet = false
    @State private var showingShareSheet = false
    @State private var exportedFileURL: URL?
    
    private let tabs = ["Summary", "Tables", "Charts", "Export"]
    
    init() {
        let manager = AnalysisManager()
        self._analysisManager = StateObject(wrappedValue: manager)
        self._exportManager = StateObject(wrappedValue: ExportManager(analysisManager: manager))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header (minimal)
                headerView
                    .frame(height: 120) // Fixed minimal height
                
                // Tab Navigation (minimal)
                tabNavigationView
                    .frame(height: 50) // Fixed minimal height
                
                // Content (maximized)
                contentView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Analysis & Reports")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Export") {
                        showingExportSheet = true
                    }
                    .disabled(analysisManager.reportData == nil)
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle()) // Force full screen on iPad
        .sheet(isPresented: $showingExportSheet) {
            ExportSettingsView(exportManager: exportManager)
        }
        .sheet(isPresented: $showingShareSheet) {
            if let url = exportedFileURL {
                ShareSheet(activityItems: [url])
            }
        }
        .task {
            // Load sample data for demonstration
            let sampleSession = Session(
                date: Date(),
                location: "Main Pool",
                poolLength: .long,
                notes: "Sample training session"
            )
            await analysisManager.loadAnalysisData(for: sampleSession)
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 16) {
            if let analysisSession = analysisManager.analysisSession {
                VStack(alignment: .leading, spacing: 8) {
                    Text(analysisSession.session.location ?? "Unknown Location")
                        .titleLarge()
                        .foregroundColor(.textPrimary)
                    
                    HStack {
                        Text(analysisSession.formattedDate)
                            .bodyMedium()
                            .foregroundColor(.textSecondary)
                        
                        Spacer()
                        
                        Text("\(analysisSession.poolLength.rawValue)m Pool")
                            .bodyMedium()
                            .foregroundColor(.textSecondary)
                    }
                }
                .padding()
                .background(Color.backgroundSecondary)
                .cornerRadius(12)
            } else {
                Text("No session selected")
                    .titleMedium()
                    .foregroundColor(.textSecondary)
                    .padding()
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Tab Navigation
    
    private var tabNavigationView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(tabs, id: \.self) { tab in
                    Button(action: {
                        selectedTab = tab
                    }) {
                        Text(tab)
                            .bodyMedium()
                            .foregroundColor(selectedTab == tab ? .white : .textPrimary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(selectedTab == tab ? Color.interactivePrimary : Color.clear)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Content View
    
    @ViewBuilder
    private var contentView: some View {
        if analysisManager.isLoading {
            loadingView
        } else if let errorState = analysisManager.errorState {
            errorView(message: errorState.message)
        } else if let reportData = analysisManager.reportData {
            switch selectedTab {
            case "Summary":
                summaryView(reportData: reportData)
            case "Tables":
                tablesView(reportData: reportData)
            case "Charts":
                chartsView(reportData: reportData)
            case "Export":
                exportView
            default:
                summaryView(reportData: reportData)
            }
        } else {
            emptyStateView
        }
    }
    
    // MARK: - Summary View
    
    private func summaryView(reportData: ReportData) -> some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                SummaryCard(summary: reportData.summary)
                
                if let analysisSession = analysisManager.analysisSession {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Session Details")
                            .titleMedium()
                            .foregroundColor(.textPrimary)
                        
                        VStack(spacing: 8) {
                            DetailRow(label: "Athletes", value: "\(analysisSession.totalAthletes)")
                            DetailRow(label: "Series", value: "\(analysisSession.totalSeries)")
                            DetailRow(label: "Repetitions", value: "\(analysisSession.totalReps)")
                            
                            if let notes = analysisSession.notes {
                                DetailRow(label: "Notes", value: notes)
                            }
                        }
                    }
                    .padding()
                    .background(Color.backgroundSecondary)
                    .cornerRadius(12)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Tables View
    
    private func tablesView(reportData: ReportData) -> some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(reportData.tables) { table in
                    TableContainer(table: table)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Charts View
    
    private func chartsView(reportData: ReportData) -> some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(reportData.charts) { chart in
                    ChartContainer(chart: chart)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Export View
    
    private var exportView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ExportSettingsView(exportManager: exportManager)
                
                if exportManager.isExporting {
                    VStack(spacing: 12) {
                        ProgressView(value: exportManager.exportProgress)
                            .progressViewStyle(LinearProgressViewStyle())
                        
                        Text("Exporting... \(Int(exportManager.exportProgress * 100))%")
                            .bodyMedium()
                            .foregroundColor(.textSecondary)
                    }
                    .padding()
                    .background(Color.backgroundSecondary)
                    .cornerRadius(12)
                }
                
                if let errorMessage = exportManager.errorMessage {
                    Text(errorMessage)
                        .bodyMedium()
                        .foregroundColor(.danger)
                        .padding()
                        .background(Color.backgroundSecondary)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Loading analysis data...")
                .bodyMedium()
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.danger)
            
            Text("Error")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            Text(message)
                .bodyMedium()
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
            
            Button("Retry") {
                Task {
                    if let session = analysisManager.selectedSession {
                        await analysisManager.loadAnalysisData(for: session)
                    }
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Empty State View
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.largeTitle)
                .foregroundColor(.textSecondary)
            
            Text("No Analysis Data")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            Text("Select a training session to view analysis and reports")
                .bodyMedium()
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Supporting Views

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .bodyMedium()
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            Text(value)
                .bodyMedium()
                .foregroundColor(.textPrimary)
                .fontWeight(.medium)
        }
    }
}

struct ExportSettingsView: View {
    @ObservedObject var exportManager: ExportManager
    @Environment(\.dismiss) private var dismiss
    @State private var showingShareSheet = false
    @State private var exportedFileURL: URL?
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Export Settings")
                .titleMedium()
                .foregroundColor(.textPrimary)
            
            VStack(spacing: 12) {
                Picker("Format", selection: Binding(
                    get: { exportManager.analysisManager.exportConfig.format },
                    set: { exportManager.analysisManager.exportConfig.format = $0 }
                )) {
                    ForEach(ExportFormat.allCases, id: \.self) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                
                Toggle("Include Date", isOn: Binding(
                    get: { exportManager.analysisManager.exportConfig.includeDate },
                    set: { exportManager.analysisManager.exportConfig.includeDate = $0 }
                ))
                Toggle("Include Pool Info", isOn: Binding(
                    get: { exportManager.analysisManager.exportConfig.includePool },
                    set: { exportManager.analysisManager.exportConfig.includePool = $0 }
                ))
                Toggle("Include Notes", isOn: Binding(
                    get: { exportManager.analysisManager.exportConfig.includeNotes },
                    set: { exportManager.analysisManager.exportConfig.includeNotes = $0 }
                ))
                
                TextField("Club Name", text: Binding(
                    get: { exportManager.analysisManager.exportConfig.clubName },
                    set: { exportManager.analysisManager.exportConfig.clubName = $0 }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            HStack(spacing: 12) {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(SecondaryButtonStyle())
                
                Button("Export") {
                    Task {
                        do {
                            let url = try await exportManager.exportReport()
                            exportedFileURL = url
                            showingShareSheet = true
                            dismiss()
                        } catch {
                            // Error is handled by the ExportManager
                        }
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(exportManager.isExporting)
            }
        }
        .padding()
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
        .sheet(isPresented: $showingShareSheet) {
            if let url = exportedFileURL {
                ShareSheet(activityItems: [url])
            }
        }
    }
}

// MARK: - Button Styles

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.blue)
                    .opacity(configuration.isPressed ? 0.8 : 1.0)
            )
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body)
            .foregroundColor(.primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.secondary, lineWidth: 1)
                    .opacity(configuration.isPressed ? 0.8 : 1.0)
            )
    }
}

#Preview {
    AnalysisView()
}
