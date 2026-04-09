//
//  AuthManager.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

@Observable @MainActor
final class AuthManager {
    private let service: SupabaseAuthService
    var authState: AuthenticationState = .notDetermined
    var currentUserId: UUID?
    var error: Error?
    init(service: SupabaseAuthService) {
        self.service = service
    }
    
    func login(withEmail email: String, password: String) async {
        do {
            self.authState = try await service.login(withEmail: email, password: password) // if try fails, hit the catch block
            currentUserId = service.getUserId() // grab user's unqiue ID at login
            
        } catch {
            self.error = error
            print("DEBUG: Error logging in \(error)")
        }
    }
    
    // create user on backend
    func signUp(withEmail email: String, password: String) async {
        do {
            self.authState = try await service.signUp(withEmail: email, password: password)
        } catch {
            self.error = error
            print("DEBUG: Error signing up \(error)")
        }
    }
    
    func signOut() async {
        do {
            try await service.signOut() // sign out on server side
            self.authState = .notAuthenticated // sign out on client side
        } catch {
            self.error = error
            print("DEBUG: Error signing out \(error)")
        }
    }
    
    // if user logged in show main UI, if not show login UI
    func getAuthState() async {
        do {
            self.authState = try await service.getAuthState()
        } catch {
            self.error = error
            print("DEBUG: Error getting auth state \(error)")
        }
    }
}
