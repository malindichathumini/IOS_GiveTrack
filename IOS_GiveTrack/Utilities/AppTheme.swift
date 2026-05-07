import SwiftUI

struct AppTheme {
    // MARK: - Brand Colors
    static let primary      = Color(hex: "#4CAF50")
    static let primaryLight = Color(hex: "#E8F5E9")
    static let primaryMid   = Color(hex: "#66BB6A")

    static let background   = Color(hex: "#F5F3EE")
    static let cardBg       = Color.white
    static let textPrimary  = Color(hex: "#1A1A1A")
    static let textSecondary = Color(hex: "#6B6B6B")

    static let urgent   = Color(hex: "#FF5252")
    static let active   = Color(hex: "#4CAF50")
    static let warning  = Color(hex: "#FF9800")
}

// MARK: - Color from Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
