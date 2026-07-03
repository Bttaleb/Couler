//
//  AuthManager.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

@Observable @MainActor
final class AuthManager {
    private let service: AuthService
    var authState: AuthenticationState = .notDetermined
    var currentUserId: UUID?
    var error: Error?

    init(service: AuthService) {
        self.service = service
    }

    /// Clears the last auth error (e.g. when the user edits the login form).
    func dismissAuthError() {
        error = nil
    }

    func login(withEmail email: String, password: String) async {
        do {
            self.error = nil
            self.authState = try await service.login(withEmail: email, password: password)  // if try fails, hit the catch block
            currentUserId = service.getUserId()  // grab user's unqiue ID at login

        } catch {
            self.error = error
            print("DEBUG: Error logging in \(error)")
        }
    }

    // create user on backend
    func signUp(withEmail email: String, password: String) async {
        do {
            self.authState = try await service.signUp(withEmail: email, password: password)
            currentUserId = service.getUserId()
        } catch {
            self.error = error
            print("DEBUG: Error signing up \(error)")
        }
    }

    func signOut() async {
        do {
            try await service.signOut()  // sign out on server side
            self.authState = .notAuthenticated  // sign out on client side
            currentUserId = nil
        } catch {
            self.error = error
            print("DEBUG: Error signing out \(error)")
        }
    }

    func loadProfileCredentialSummary() async throws -> ProfileCredentialSummary {
        try await service.loadProfileCredentialSummary()
    }

    func changePasswordWithValidation(
        currentPassword: String,
        newPassword: String,
        confirmPassword: String
    ) async throws {
        guard newPassword == confirmPassword else {
            throw ProfileAuthError.passwordConfirmationMismatch
        }
        let trimmedNew = newPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedNew.count >= 6 else {
            throw ProfileAuthError.passwordTooShort
        }
        let summary = try await service.loadProfileCredentialSummary()
        guard summary.emailDisplay != "—", !summary.emailDisplay.isEmpty else {
            throw ProfileAuthError.invalidEmailAddress
        }
        try await service.verifyCurrentPasswordAndUpdateToNew(
            email: summary.emailDisplay,
            currentPassword: currentPassword,
            newPassword: trimmedNew
        )
    }

    func deleteAccountThroughBackendIfAvailable() async throws {
        try await service.deleteAuthenticatedAccount()
        self.authState = .notAuthenticated
        currentUserId = nil
    }

    // if user logged in show main UI, if not show login UI
    func getAuthState() async {
        do {
            self.authState = try await service.getAuthState()
            if self.authState == .authenticated {
                currentUserId = service.getUserId()
            } else {
                currentUserId = nil
            }
        } catch {
            self.error = error
            print("DEBUG: Error getting auth state \(error)")
        }
    }
}
