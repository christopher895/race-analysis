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

    var displayName: String { rawValue }
}
