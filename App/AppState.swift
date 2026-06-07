import Foundation
import Observation

@Observable
final class AppState {
    var currentUser: UserProfile?
    var hasCompletedOnboarding: Bool
    var analyses: [Analysis] = []

    var isAuthenticated: Bool { currentUser != nil }

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }

    func completeOnboarding(poolLength: PoolLength) {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        UserDefaults.standard.set(poolLength.rawValue, forKey: "preferredPoolLength")
        hasCompletedOnboarding = true
    }

    var preferredPoolLength: PoolLength {
        get {
            let raw = UserDefaults.standard.string(forKey: "preferredPoolLength") ?? ""
            return PoolLength(rawValue: raw) ?? .meters25
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "preferredPoolLength")
        }
    }

    func addAnalysis(_ analysis: Analysis) {
        analyses.insert(analysis, at: 0)
    }

    func removeAnalysis(id: UUID) {
        analyses.removeAll { $0.id == id }
    }
}
