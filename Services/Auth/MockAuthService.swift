import Foundation

final class MockAuthService: AuthServiceProtocol {
    private(set) var currentUser: UserProfile?

    var isAuthenticated: Bool { currentUser != nil }

    func signUp(email: String, password: String) async throws -> UserProfile {
        try await Task.sleep(nanoseconds: 500_000_000)
        let profile = UserProfile(
            id: UUID(),
            displayName: email.components(separatedBy: "@").first ?? "Swimmer",
            email: email,
            preferredPoolLength: .meters25,
            subscriptionStatus: .free,
            analysesThisMonth: 0,
            monthResetDate: nil
        )
        currentUser = profile
        return profile
    }

    func signIn(email: String, password: String) async throws -> UserProfile {
        try await Task.sleep(nanoseconds: 500_000_000)
        guard email.contains("@") else { throw AuthError.invalidCredentials }
        let profile = UserProfile(
            id: UUID(),
            displayName: email.components(separatedBy: "@").first ?? "Swimmer",
            email: email,
            preferredPoolLength: .meters25,
            subscriptionStatus: .free,
            analysesThisMonth: 0,
            monthResetDate: nil
        )
        currentUser = profile
        return profile
    }

    func signOut() async throws {
        currentUser = nil
    }

    func deleteAccount() async throws {
        currentUser = nil
    }
}
