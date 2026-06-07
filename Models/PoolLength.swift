enum PoolLength: String, Codable, CaseIterable, Identifiable {
    case meters25 = "25m"
    case yards25 = "25yd"
    case meters50 = "50m"

    var id: String { rawValue }

    var meters: Double {
        switch self {
        case .meters25: return 25.0
        case .yards25:  return 22.86
        case .meters50: return 50.0
        }
    }

    // Short code used everywhere in UI (LCM / SCY / SCM)
    var displayName: String {
        switch self {
        case .meters25: return "SCM"
        case .yards25:  return "SCY"
        case .meters50: return "LCM"
        }
    }

    // Full label used for tooltips and Settings detail
    var fullName: String {
        switch self {
        case .meters25: return "SCM · 25 meters"
        case .yards25:  return "SCY · 25 yards"
        case .meters50: return "LCM · 50 meters"
        }
    }
}
