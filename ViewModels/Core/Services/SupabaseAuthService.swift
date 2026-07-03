//
//  SupabaseAuthService.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation
import Supabase

private struct DeleteAccountFunctionResponse: Decodable {
    let ok: Bool?
    let error: String?
}

private enum DeleteAccountInvokeDiagnostics {
    /// When `functions.invoke` fails with HTTP error, Supabase embeds `{ "error": "..." }` in the response body — surfacing it avoids opaque "status code 500" alerts.
    static func detail(from invokeFailure: Error) -> String? {
        scan(value: invokeFailure, remainingDepth: 12)
    }

    private static func scan(value: Any, remainingDepth: Int) -> String? {
        guard remainingDepth > 0 else { return nil }

        if let data = value as? Data {
            return decodeErrorField(from: data)
        }

        let mirror = Mirror(reflecting: value)
        for child in mirror.children {
            if let detail = scan(value: child.value, remainingDepth: remainingDepth - 1) {
                return detail
            }
        }

        return nil
    }

    private static func decodeErrorField(from data: Data) -> String? {
        guard !data.isEmpty else { return nil }
        guard let decoded = try? JSONDecoder().decode(DeleteAccountFunctionResponse.self, from: data) else {
            return nil
        }
        let trimmed = decoded.error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }
}

struct SupabaseAuthService: AuthService {

    /// Must match `DatabaseService` / `StorageService` — otherwise sign-in attaches the JWT to a different client than PostgREST (RLS sees `anon`, inserts fail).
    private let client: SupabaseClient

    init() {
        self.client = supabase
    }

    func login(withEmail email: String, password: String) async throws -> AuthenticationState {
        try await client.auth.signIn(email: email, password: password)  // if try FAILS, it never reaches authenticated state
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

    func loadProfileCredentialSummary() async throws -> ProfileCredentialSummary {
        let session = try await client.auth.session
        let user = session.user
        let email = user.email?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let username: String = {
            if let meta = user.userMetadata["full_name"],
               let full = meta.stringValue {
                let t = full.trimmingCharacters(in: .whitespacesAndNewlines)
                if !t.isEmpty { return t }
            }
            if let prefix = email.split(separator: "@").first.map(String.init), !prefix.isEmpty {
                return prefix
            }
            return email.isEmpty ? "—" : email
        }()
        let emailLine = email.isEmpty ? "—" : email
        return ProfileCredentialSummary(usernameDisplay: username, emailDisplay: emailLine)
    }

    func verifyCurrentPasswordAndUpdateToNew(email: String, currentPassword: String, newPassword: String) async throws {
        let trimmedMail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedMail.isEmpty else {
            throw ProfileAuthError.invalidEmailAddress
        }
        try await client.auth.signIn(email: trimmedMail, password: currentPassword)
        try await client.auth.update(user: UserAttributes(password: newPassword))
    }

    /// Deletes app data (`admin_delete_account_data`), storage prefixes under `{userId}/`, then removes the Auth user via Edge Function `delete-account`.
    func deleteAuthenticatedAccount() async throws {
        let response: DeleteAccountFunctionResponse
        do {
            response = try await client.functions.invoke(
                "delete-account",
                options: FunctionInvokeOptions(body: [String: String]())
            )
        } catch {
            let detailMessage = DeleteAccountInvokeDiagnostics.detail(from: error)
                ?? error.localizedDescription
            throw ProfileAuthError.accountDeletionFailed(detailMessage)
        }

        guard response.ok == true else {
            throw ProfileAuthError.accountDeletionFailed(response.error)
        }

        try? await client.auth.signOut()
    }

    // if user logged in show main UI, if not show login UI
    func getAuthState() async throws -> AuthenticationState {
        let user = try? await client.auth.session.user  // user is nullable, if nil -> user is not authenticated
        return user == nil ? .notAuthenticated : .authenticated  // if its not nil, user is authenticated
    }

    func getUserId() -> UUID? {
        client.auth.currentUser?.id
    }

}
