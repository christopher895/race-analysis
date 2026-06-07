enum ConfidenceLevel: String, Codable, CaseIterable {
    case high
    case medium
    case low
    case unavailable

    var displayText: String {
        switch self {
        case .high: return "High"
        case .medium: return "Medium"
        case .low: return "Low"
        case .unavailable: return "N/A"
        }
    }

    var isUsable: Bool {
        self != .unavailable
    }
}
