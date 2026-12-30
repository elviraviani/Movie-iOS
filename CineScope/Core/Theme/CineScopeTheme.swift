import SwiftUI

enum MovieTheme {
    static let background = Color(red: 13 / 255, green: 15 / 255, blue: 20 / 255)        // #0D0F14
    static let surface = Color(red: 22 / 255, green: 26 / 255, blue: 34 / 255)           // #161A22
    static let surfaceVariant = Color(red: 32 / 255, green: 38 / 255, blue: 51 / 255)    // #202633
    static let outline = Color(red: 46 / 255, green: 53 / 255, blue: 69 / 255)           // #2E3545
    static let primary = Color(red: 229 / 255, green: 57 / 255, blue: 53 / 255)          // #E53935
    static let secondary = Color(red: 245 / 255, green: 183 / 255, blue: 0 / 255)        // #F5B700
    static let textPrimary = Color(red: 243 / 255, green: 245 / 255, blue: 248 / 255)    // #F3F5F8
    static let textSecondary = Color(red: 160 / 255, green: 168 / 255, blue: 184 / 255)  // #A0A8B8
    static let errorContainer = Color(red: 58 / 255, green: 26 / 255, blue: 29 / 255)    // #3A1A1D
    static let onErrorContainer = Color(red: 255 / 255, green: 180 / 255, blue: 171 / 255) // #FFB4AB

    static let genreGradients: [[Color]] = [
        [Color(hex: 0x7F1D1D), Color(hex: 0x3B0E14)],
        [Color(hex: 0x1E3A8A), Color(hex: 0x111C3D)],
        [Color(hex: 0x065F46), Color(hex: 0x0A2E26)],
        [Color(hex: 0x78350F), Color(hex: 0x331807)],
        [Color(hex: 0x581C87), Color(hex: 0x280D3F)],
        [Color(hex: 0x0F766E), Color(hex: 0x0A2F2C)],
        [Color(hex: 0x9D174D), Color(hex: 0x3B0B21)],
        [Color(hex: 0x334155), Color(hex: 0x151C26)]
    ]
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}
