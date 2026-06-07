import Foundation

struct UserProfile: Codable {
    let id: UUID
    var displayName: String
    var email: String
    var preferredPoolLength: PoolLength
    var subscriptionStatus: SubscriptionStatus
    var analysesThisMonth: Int
    var monthResetDate: Date?

    enum SubscriptionStatus: String, Codable {
        case free
        case pro

        var displayName: String {
            switch self {
            case .free: return "Free"
            case .pro:  return "Pro"
            }
        }

        var maxAnalysesPerMonth: Int {
            switch self {
            case .free: return 3
            case .pro:  return Int.max
            }
        }
    }

    var hasAnalysesRemaining: Bool {
        subscriptionStatus == .pro || analysesThisMonth < subscriptionStatus.maxAnalysesPerMonth
    }

    var remainingFreeAnalyses: Int {
        max(0, subscriptionStatus.maxAnalysesPerMonth - analysesThisMonth)
    }
}
