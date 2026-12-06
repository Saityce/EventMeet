import SwiftUI

// Global renk ve tipografi yardımcıları
struct AppTheme {
    static let cornerRadius: CGFloat = 14
}

extension Color {
    static let emPrimary = Color(hex: "6C63FF")
    static let emSecondary = Color(hex: "FF6B35")
    static let emBackground = Color(hex: "F8F9FA")
    static let emText = Color(hex: "2D3748")

    init(hex: String, alpha: Double = 1.0) {
        var hexSanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hexSanitized.count {
        case 3: // RGB (12-bit)
            (r, g, b) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: alpha)
    }
}

extension LinearGradient {
    static var emCardGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [Color.emPrimary.opacity(0.15), Color.emSecondary.opacity(0.15)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension Font {
    static func emTitle(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .default) }
    static func emBody(_ size: CGFloat) -> Font { .system(size: size, weight: .regular, design: .default) }
    static func emMedium(_ size: CGFloat) -> Font { .system(size: size, weight: .medium, design: .default) }
}


