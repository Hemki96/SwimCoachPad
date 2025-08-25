import SwiftUI

// MARK: - Typography System
struct Typography {
    // MARK: - Large Display Timer (for main timer display)
    static let largeDisplayTimer = Font.system(size: 72, weight: .bold, design: .monospaced)
    
    // MARK: - Title Styles
    static let titleLarge = Font.system(size: 34, weight: .bold, design: .default)
    static let titleMedium = Font.system(size: 28, weight: .semibold, design: .default)
    static let titleSmall = Font.system(size: 22, weight: .semibold, design: .default)
    
    // MARK: - Body Styles
    static let bodyLarge = Font.system(size: 17, weight: .regular, design: .default)
    static let bodyMedium = Font.system(size: 15, weight: .regular, design: .default)
    static let bodySmall = Font.system(size: 13, weight: .regular, design: .default)
    
    // MARK: - Caption Styles
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
    static let captionSmall = Font.system(size: 11, weight: .regular, design: .default)
    
    // MARK: - Monospaced Styles (for timers, numbers)
    static let monospacedLarge = Font.system(size: 24, weight: .medium, design: .monospaced)
    static let monospacedMedium = Font.system(size: 17, weight: .regular, design: .monospaced)
    static let monospacedSmall = Font.system(size: 13, weight: .regular, design: .monospaced)
}

// MARK: - Text Style Extensions
extension Text {
    func largeDisplayTimer() -> some View {
        self.font(Typography.largeDisplayTimer)
            .foregroundColor(.textPrimary)
    }
    
    func titleLarge() -> some View {
        self.font(Typography.titleLarge)
            .foregroundColor(.textPrimary)
    }
    
    func titleMedium() -> some View {
        self.font(Typography.titleMedium)
            .foregroundColor(.textPrimary)
    }
    
    func titleSmall() -> some View {
        self.font(Typography.titleSmall)
            .foregroundColor(.textPrimary)
    }
    
    func bodyLarge() -> some View {
        self.font(Typography.bodyLarge)
            .foregroundColor(.textPrimary)
    }
    
    func bodyMedium() -> some View {
        self.font(Typography.bodyMedium)
            .foregroundColor(.textSecondary)
    }
    
    func bodySmall() -> some View {
        self.font(Typography.bodySmall)
            .foregroundColor(.textTertiary)
    }
    
    func caption() -> some View {
        self.font(Typography.caption)
            .foregroundColor(.textTertiary)
    }
    
    func monospacedLarge() -> some View {
        self.font(Typography.monospacedLarge)
            .foregroundColor(.textPrimary)
    }
    
    func monospacedMedium() -> some View {
        self.font(Typography.monospacedMedium)
            .foregroundColor(.textPrimary)
    }
    
    func monospacedSmall() -> some View {
        self.font(Typography.monospacedSmall)
            .foregroundColor(.textSecondary)
    }
}
