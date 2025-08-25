import Foundation
import SwiftUI
import PDFKit
import UniformTypeIdentifiers

@MainActor
class ExportManager: ObservableObject {
    @Published var isExporting = false
    @Published var exportProgress: Double = 0.0
    @Published var errorMessage: String?
    
    var analysisManager: AnalysisManager
    
    init(analysisManager: AnalysisManager) {
        self.analysisManager = analysisManager
    }
    
    // MARK: - Export Functions
    
    func exportReport() async throws -> URL {
        guard let reportData = analysisManager.reportData else {
            throw ExportError.noDataAvailable
        }
        
        isExporting = true
        exportProgress = 0.0
        errorMessage = nil
        
        defer {
            isExporting = false
            exportProgress = 0.0
        }
        
        do {
            let url = try await performExport(reportData: reportData)
            exportProgress = 1.0
            return url
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    private func performExport(reportData: ReportData) async throws -> URL {
        switch analysisManager.exportConfig.format {
        case .csv:
            return try await exportToCSV(reportData: reportData)
        case .json:
            return try await exportToJSON(reportData: reportData)
        case .pdf:
            return try await exportToPDF(reportData: reportData)
        }
    }
    
    // MARK: - CSV Export
    
    private func exportToCSV(reportData: ReportData) async throws -> URL {
        exportProgress = 0.1
        
        var csvContent = generateCSVHeader(reportData: reportData)
        exportProgress = 0.3
        
        csvContent += generateCSVTables(reportData: reportData)
        exportProgress = 0.7
        
        csvContent += generateCSVSummary(reportData: reportData)
        exportProgress = 0.9
        
        let url = try saveFile(content: csvContent, extension: "csv")
        exportProgress = 1.0
        
        return url
    }
    
    private func generateCSVHeader(reportData: ReportData) -> String {
        var header = "SwimCoachPad Analysis Report\n"
        header += "Generated: \(DateFormatter.exportDateFormatter.string(from: Date()))\n"
        
        if analysisManager.exportConfig.includeDate {
            header += "Session Date: \(reportData.analysisSession.formattedDate)\n"
        }
        
        if analysisManager.exportConfig.includePool {
            header += "Pool Length: \(reportData.analysisSession.poolLength.rawValue)m\n"
        }
        
        if let location = reportData.analysisSession.location, analysisManager.exportConfig.includePool {
            header += "Location: \(location)\n"
        }
        
        if let notes = reportData.analysisSession.notes, analysisManager.exportConfig.includeNotes {
            header += "Notes: \(notes)\n"
        }
        
        header += "\n"
        return header
    }
    
    private func generateCSVTables(reportData: ReportData) -> String {
        var tablesContent = ""
        
        for table in reportData.tables {
            tablesContent += "\(table.title)\n"
            tablesContent += table.headers.joined(separator: ",") + "\n"
            
            for row in table.rows {
                let escapedRow = row.map { escapeCSVField($0) }
                tablesContent += escapedRow.joined(separator: ",") + "\n"
            }
            
            tablesContent += "\n"
        }
        
        return tablesContent
    }
    
    private func generateCSVSummary(reportData: ReportData) -> String {
        var summary = "Summary Statistics\n"
        summary += "Metric,Value\n"
        summary += "Total Athletes,\(reportData.summary.totalAthletes)\n"
        summary += "Total Series,\(reportData.summary.totalSeries)\n"
        summary += "Total Repetitions,\(reportData.summary.totalReps)\n"
        summary += "Average Pace,\(formatPaceForCSV(reportData.summary.averagePace))\n"
        summary += "Best Pace,\(formatPaceForCSV(reportData.summary.bestPace))\n"
        summary += "Worst Pace,\(formatPaceForCSV(reportData.summary.worstPace))\n"
        summary += "Consistency Score,\(String(format: "%.2f%%", reportData.summary.consistencyScore * 100))\n"
        
        return summary
    }
    
    private func escapeCSVField(_ field: String) -> String {
        if field.contains(",") || field.contains("\"") || field.contains("\n") {
            return "\"\(field.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return field
    }
    
    private func formatPaceForCSV(_ pace: Double) -> String {
        let minutes = Int(pace) / 60
        let seconds = Int(pace) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    // MARK: - JSON Export
    
    private func exportToJSON(reportData: ReportData) async throws -> URL {
        exportProgress = 0.1
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        
        exportProgress = 0.5
        
        let jsonData = try encoder.encode(reportData)
        exportProgress = 0.8
        
        let url = try saveFile(data: jsonData, extension: "json")
        exportProgress = 1.0
        
        return url
    }
    
    // MARK: - PDF Export
    
    private func exportToPDF(reportData: ReportData) async throws -> URL {
        exportProgress = 0.1
        
        let pdfData = try await generatePDFData(reportData: reportData)
        exportProgress = 0.8
        
        let url = try saveFile(data: pdfData, extension: "pdf")
        exportProgress = 1.0
        
        return url
    }
    
    private func generatePDFData(reportData: ReportData) async throws -> Data {
        let pdfMetaData = [
            kCGPDFContextCreator as String: "SwimCoachPad",
            kCGPDFContextAuthor as String: "SwimCoachPad Analysis",
            kCGPDFContextTitle as String: "Analysis Report"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4 size
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let pdfData = renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 50
            
            // Header
            yPosition = drawPDFHeader(reportData: reportData, yPosition: yPosition, pageRect: pageRect)
            
            // Summary
            yPosition = drawPDFSummary(reportData: reportData, yPosition: yPosition, pageRect: pageRect)
            
            // Tables
            for table in reportData.tables {
                yPosition = drawPDFTable(table: table, yPosition: yPosition, pageRect: pageRect, context: context)
            }
        }
        
        return pdfData
    }
    
    private func drawPDFHeader(reportData: ReportData, yPosition: CGFloat, pageRect: CGRect) -> CGFloat {
        var currentY = yPosition
        
        // Title
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 24),
            .foregroundColor: UIColor.label
        ]
        
        let titleString = "SwimCoachPad Analysis Report"
        let titleSize = titleString.size(withAttributes: titleAttributes)
        titleString.draw(at: CGPoint(x: 50, y: currentY), withAttributes: titleAttributes)
        currentY += titleSize.height + 20
        
        // Session info
        let infoAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.secondaryLabel
        ]
        
        let infoStrings = [
            "Date: \(reportData.analysisSession.formattedDate)",
            "Location: \(reportData.analysisSession.location ?? "N/A")",
            "Pool Length: \(reportData.analysisSession.poolLength.rawValue)m"
        ]
        
        for infoString in infoStrings {
            infoString.draw(at: CGPoint(x: 50, y: currentY), withAttributes: infoAttributes)
            currentY += 20
        }
        
        return currentY + 30
    }
    
    private func drawPDFSummary(reportData: ReportData, yPosition: CGFloat, pageRect: CGRect) -> CGFloat {
        var currentY = yPosition
        
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 18),
            .foregroundColor: UIColor.label
        ]
        
        let titleString = "Summary"
        titleString.draw(at: CGPoint(x: 50, y: currentY), withAttributes: titleAttributes)
        currentY += 30
        
        let summaryAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12),
            .foregroundColor: UIColor.label
        ]
        
        let summaryStrings = [
            "Total Athletes: \(reportData.summary.totalAthletes)",
            "Total Series: \(reportData.summary.totalSeries)",
            "Total Repetitions: \(reportData.summary.totalReps)",
            "Average Pace: \(formatPaceForPDF(reportData.summary.averagePace))",
            "Consistency Score: \(String(format: "%.1f%%", reportData.summary.consistencyScore * 100))"
        ]
        
        for summaryString in summaryStrings {
            summaryString.draw(at: CGPoint(x: 50, y: currentY), withAttributes: summaryAttributes)
            currentY += 18
        }
        
        return currentY + 30
    }
    
    private func drawPDFTable(table: ReportTable, yPosition: CGFloat, pageRect: CGRect, context: UIGraphicsPDFRendererContext) -> CGFloat {
        var currentY = yPosition
        
        // Check if we need a new page
        if currentY > pageRect.height - 200 {
            context.beginPage()
            currentY = 50
        }
        
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 16),
            .foregroundColor: UIColor.label
        ]
        
        let titleString = table.title
        titleString.draw(at: CGPoint(x: 50, y: currentY), withAttributes: titleAttributes)
        currentY += 25
        
        // Table headers
        let headerAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 12),
            .foregroundColor: UIColor.label
        ]
        
        let cellWidth: CGFloat = (pageRect.width - 100) / CGFloat(table.headers.count)
        let cellHeight: CGFloat = 20
        
        // Draw header background
        let headerRect = CGRect(x: 50, y: currentY, width: pageRect.width - 100, height: cellHeight)
        UIColor.systemGray5.setFill()
        UIRectFill(headerRect)
        
        // Draw header text
        for (index, header) in table.headers.enumerated() {
            let x = 50 + CGFloat(index) * cellWidth
            let headerRect = CGRect(x: x, y: currentY, width: cellWidth, height: cellHeight)
            header.draw(in: headerRect, withAttributes: headerAttributes)
        }
        currentY += cellHeight
        
        // Table rows
        let rowAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.label
        ]
        
        for (rowIndex, row) in table.rows.enumerated() {
            // Check if we need a new page
            if currentY > pageRect.height - 100 {
                context.beginPage()
                currentY = 50
            }
            
            // Alternate row colors
            if rowIndex % 2 == 0 {
                let rowRect = CGRect(x: 50, y: currentY, width: pageRect.width - 100, height: cellHeight)
                UIColor.systemGray6.setFill()
                UIRectFill(rowRect)
            }
            
            for (cellIndex, cell) in row.enumerated() {
                let x = 50 + CGFloat(cellIndex) * cellWidth
                let cellRect = CGRect(x: x, y: currentY, width: cellWidth, height: cellHeight)
                cell.draw(in: cellRect, withAttributes: rowAttributes)
            }
            currentY += cellHeight
        }
        
        return currentY + 30
    }
    
    private func formatPaceForPDF(_ pace: Double) -> String {
        let minutes = Int(pace) / 60
        let seconds = Int(pace) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    // MARK: - File Management
    
    private func saveFile(content: String, extension fileExtension: String) throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "swim_analysis_\(Date().timeIntervalSince1970).\(fileExtension)"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        try content.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
    
    private func saveFile(data: Data, extension fileExtension: String) throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "swim_analysis_\(Date().timeIntervalSince1970).\(fileExtension)"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        try data.write(to: fileURL)
        return fileURL
    }
}

// MARK: - ShareSheet Integration

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]?
    
    init(activityItems: [Any], applicationActivities: [UIActivity]? = nil) {
        self.activityItems = activityItems
        self.applicationActivities = applicationActivities
    }
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: applicationActivities
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Extensions

extension DateFormatter {
    static let exportDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

// MARK: - Errors

enum ExportError: LocalizedError {
    case noDataAvailable
    case pdfGenerationFailed
    case fileSaveFailed
    
    var errorDescription: String? {
        switch self {
        case .noDataAvailable:
            return "No data available for export"
        case .pdfGenerationFailed:
            return "Failed to generate PDF"
        case .fileSaveFailed:
            return "Failed to save file"
        }
    }
}
