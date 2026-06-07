enum EventType: String, Codable, CaseIterable, Identifiable {
    case free50 = "50 Free"
    case free100 = "100 Free"
    case free200 = "200 Free"

    var id: String { rawValue }

    var lengthCount: Int {
        switch self {
        case .free50: return 2
        case .free100: return 4
        case .free200: return 8
        }
    }

    var expectedDurationRange: ClosedRange<Double> {
        switch self {
        case .free50:  return 20...60
        case .free100: return 45...120
        case .free200: return 100...240
        }
    }
}
