//
//  SupabaseAuthService.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation
import Supabase

struct SupabaseAuthService {
    
    private let client: SupabaseClient
    
    init() {
        self.client = SupabaseClient.init(
            supabaseURL: URL(string: AppConstants.projectURLString)!,
            supabaseKey: AppConstants.projectAPIKey
        )
    }
    
    func login(withEmail email: String, password: String) async throws -> AuthenticationState {
        try await client.auth.signIn(email: email, password: password) // if try FAILS, it never reaches authenticated state
        return .authenticated
    }
    
    // create user on backend
    func signUp(withEmail email: String, password: String) async throws -> AuthenticationState {
        try await client.auth.signUp(email: email, password: password)
        return .authenticated
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
    
    // if user logged in show main UI, if not show login UI
    func getAuthState() async throws -> AuthenticationState {
        let user = try? await client.auth.session.user // user is nullable, if nil -> user is not authenticated
        return user == nil ? .notAuthenticated : .authenticated // if its not nil, user is authenticated
    }
    
    func getUserId() -> UUID? {
        client.auth.currentUser?.id
    }
    
}
