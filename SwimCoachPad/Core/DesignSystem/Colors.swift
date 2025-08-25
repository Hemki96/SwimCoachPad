import SwiftUI

// MARK: - Color System
extension Color {
    // MARK: - Semantic Colors (auto-generated from Asset Catalog)
    // success, warning, danger, neutral are now auto-generated
    
    // MARK: - Background Colors (auto-generated from Asset Catalog)
    // backgroundTertiary is now auto-generated
    
    // MARK: - Text Colors (auto-generated from Asset Catalog)
    // textTertiary is now auto-generated
    
    // MARK: - Border Colors
    static let borderPrimary = Color("BorderPrimary")
    static let borderSecondary = Color("BorderSecondary")
    
    // MARK: - Interactive Colors
    static let interactiveSecondary = Color("InteractiveSecondary")
    static let interactiveDisabled = Color("InteractiveDisabled")
}

// MARK: - Color Assets
struct ColorAssets {
    static let success = Color(red: 0.2, green: 0.8, blue: 0.4) // #33CC66
    static let warning = Color(red: 1.0, green: 0.8, blue: 0.0) // #FFCC00
    static let danger = Color(red: 1.0, green: 0.3, blue: 0.3)  // #FF4D4D
    static let neutral = Color(red: 0.6, green: 0.6, blue: 0.6) // #999999
    
    // Light Mode Backgrounds
    static let backgroundPrimaryLight = Color(red: 1.0, green: 1.0, blue: 1.0) // #FFFFFF
    static let backgroundSecondaryLight = Color(red: 0.98, green: 0.98, blue: 0.98) // #FAFAFA
    static let backgroundTertiaryLight = Color(red: 0.95, green: 0.95, blue: 0.95) // #F2F2F2
    
    // Dark Mode Backgrounds
    static let backgroundPrimaryDark = Color(red: 0.1, green: 0.1, blue: 0.1) // #1A1A1A
    static let backgroundSecondaryDark = Color(red: 0.15, green: 0.15, blue: 0.15) // #262626
    static let backgroundTertiaryDark = Color(red: 0.2, green: 0.2, blue: 0.2) // #333333
    
    // Light Mode Text
    static let textPrimaryLight = Color(red: 0.1, green: 0.1, blue: 0.1) // #1A1A1A
    static let textSecondaryLight = Color(red: 0.4, green: 0.4, blue: 0.4) // #666666
    static let textTertiaryLight = Color(red: 0.6, green: 0.6, blue: 0.6) // #999999
    
    // Dark Mode Text
    static let textPrimaryDark = Color(red: 1.0, green: 1.0, blue: 1.0) // #FFFFFF
    static let textSecondaryDark = Color(red: 0.8, green: 0.8, blue: 0.8) // #CCCCCC
    static let textTertiaryDark = Color(red: 0.6, green: 0.6, blue: 0.6) // #999999
}
