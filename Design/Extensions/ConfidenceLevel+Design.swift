import SwiftUI

extension ConfidenceLevel {
    var color: Color {
        switch self {
        case .high:        return DesignTokens.Colors.success
        case .medium:      return DesignTokens.Colors.warning
        case .low:         return DesignTokens.Colors.error
        case .unavailable: return DesignTokens.Colors.textTertiary
        }
    }

    var systemIcon: String {
        switch self {
        case .high:        return "checkmark.circle.fill"
        case .medium:      return "minus.circle.fill"
        case .low:         return "exclamationmark.circle.fill"
        case .unavailable: return "xmark.circle.fill"
        }
    }
}
