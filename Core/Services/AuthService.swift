import Foundation

// Maximum abstraction, declare what something can do withouth declaring how it can do it
// An AuthService logs in, signs up, etc.
protocol AuthService {
    func login(withEmail email: String, password: String) async throws -> AuthenticationState
    func signUp(withEmail email: String, password: String) async throws -> AuthenticationState
    func signOut() async throws
    func getAuthState() async throws -> AuthenticationState
    func getUserId() -> UUID?
}

// Mock service struct for testing
