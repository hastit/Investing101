import SwiftUI

// MARK: - Color Palette

extension Color {
    static let trading101 = Trading101Colors()
}

struct Trading101Colors {
    let primary = Color(hex: "58CC02")
    let primaryDark = Color(hex: "4CAD02")
    let secondary = Color(hex: "1CB0F6")
    let accent = Color(hex: "FF9600")
    let error = Color(hex: "FF4B4B")
    let success = Color(hex: "58CC02")
    let warning = Color(hex: "FFC800")
    
    let background = Color(hex: "131F24")
    let cardBackground = Color(hex: "1A2C35")
    let cardBackgroundLight = Color(hex: "233A45")
    let textPrimary = Color.white
    let textSecondary = Color(hex: "AFAFAF")
    let textMuted = Color(hex: "6B7B82")
    
    let xpGold = Color(hex: "FFC800")
    let streakOrange = Color(hex: "FF9600")
}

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

// MARK: - Typography

extension Font {
    static func trading101Title() -> Font {
        .system(size: 28, weight: .bold, design: .rounded)
    }
    
    static func trading101Headline() -> Font {
        .system(size: 22, weight: .bold, design: .rounded)
    }
    
    static func trading101Body() -> Font {
        .system(size: 17, weight: .regular, design: .rounded)
    }
    
    static func trading101BodyBold() -> Font {
        .system(size: 17, weight: .semibold, design: .rounded)
    }
    
    static func trading101Caption() -> Font {
        .system(size: 14, weight: .medium, design: .rounded)
    }
    
    static func trading101XP() -> Font {
        .system(size: 20, weight: .bold, design: .rounded)
    }
    
    static func trading101Large() -> Font {
        .system(size: 48, weight: .bold, design: .rounded)
    }
}

// MARK: - Spacing

struct Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius

struct CornerRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let extraLarge: CGFloat = 24
    static let pill: CGFloat = 100
}

// MARK: - Shadows

extension View {
    func cardShadow() -> some View {
        self.shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 4)
    }
    
    func buttonShadow() -> some View {
        self.shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 3)
    }
}
