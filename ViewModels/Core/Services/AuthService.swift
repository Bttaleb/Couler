import Foundation

// Maximum abstraction, declare what something can do withouth declaring how it can do it
// An AuthService logs in, signs up, etc.
protocol AuthService {
    func login(withEmail email: String, password: String) async throws -> AuthenticationState
    func signUp(withEmail email: String, password: String) async throws -> AuthenticationState
    func signOut() async throws
    func getAuthState() async throws -> AuthenticationState
    func getUserId() -> UUID?

    func loadProfileCredentialSummary() async throws -> ProfileCredentialSummary
    func verifyCurrentPasswordAndUpdateToNew(email: String, currentPassword: String, newPassword: String) async throws
    func deleteAuthenticatedAccount() async throws
}

/// Display strings for Profile (already signed in — read from Auth session metadata).
struct ProfileCredentialSummary: Equatable, Sendable {
    var usernameDisplay: String
    var emailDisplay: String
}

// Mock service struct for testing
