import SwiftUI

enum DesignTokens {
    enum Colors {
        static let navy           = Color(hex: "0A1628")
        static let navySurface    = Color(hex: "0F1F38")
        static let navySecondary  = Color(hex: "162438")
        static let cyan           = Color(hex: "00D4FF")
        static let cyanDim        = Color(hex: "00D4FF").opacity(0.15)
        static let white          = Color.white
        static let textPrimary    = Color.white
        static let textSecondary  = Color(hex: "8BA5C2")
        static let textTertiary   = Color(hex: "4A6580")
        static let success        = Color(hex: "34C759")
        static let warning        = Color(hex: "FF9F0A")
        static let error          = Color(hex: "FF3B30")
        static let divider        = Color(hex: "1E3248")
    }

    enum Typography {
        static let largeTitle  = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title       = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title2      = Font.system(size: 22, weight: .bold, design: .rounded)
        static let title3      = Font.system(size: 20, weight: .semibold, design: .rounded)
        static let headline    = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let body        = Font.system(size: 17, weight: .regular, design: .rounded)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .rounded)
        static let caption     = Font.system(size: 13, weight: .regular, design: .rounded)
        static let metric      = Font.system(size: 32, weight: .bold, design: .monospaced)
        static let metricSmall = Font.system(size: 20, weight: .semibold, design: .monospaced)
        static let metricTiny  = Font.system(size: 15, weight: .medium, design: .monospaced)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs:  CGFloat = 8
        static let sm:  CGFloat = 12
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum Radius {
        static let sm:  CGFloat = 8
        static let md:  CGFloat = 12
        static let lg:  CGFloat = 16
        static let xl:  CGFloat = 24
        static let full: CGFloat = 999
    }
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
