import Foundation

protocol AuthServiceProtocol {
    var currentUser: UserProfile? { get }
    var isAuthenticated: Bool { get }

    func signUp(email: String, password: String) async throws -> UserProfile
    func signIn(email: String, password: String) async throws -> UserProfile
    func signOut() async throws
    func deleteAccount() async throws
}

enum AuthError: LocalizedError {
    case invalidCredentials
    case emailAlreadyInUse
    case networkUnavailable
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:   return "Incorrect email or password."
        case .emailAlreadyInUse:    return "An account with this email already exists."
        case .networkUnavailable:   return "No internet connection. Please try again."
        case .unknown(let msg):     return msg
        }
    }
}
