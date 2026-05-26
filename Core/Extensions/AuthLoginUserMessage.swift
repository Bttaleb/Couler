//
//  AuthLoginUserMessage.swift
//  Atelier
//
//  Maps Supabase GoTrue / transport errors into short copy for the login form.
//

import Foundation

enum AuthLoginUserMessage {
    /// User-facing sentence for login failures (wrong password, unknown email, network, etc.).
    static func message(for error: Error) -> String {
        let blob = lowercasedBlob(
            error.localizedDescription,
            (error as NSError).localizedFailureReason,
            (error as NSError).userInfo[NSLocalizedDescriptionKey] as? String,
            String(describing: error)
        )

        if let mapped = mapKnownSupabasePhrases(blob) {
            return mapped
        }

        if let localized = error as? LocalizedError,
           let desc = localized.errorDescription?.trimmingCharacters(in: .whitespacesAndNewlines),
           !desc.isEmpty {
            return desc
        }

        let trimmed = error.localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Something went wrong. Please try again." : trimmed
    }

    private static func lowercasedBlob(_ parts: String?...) -> String {
        parts.compactMap { $0 }.joined(separator: " ").lowercased()
    }

    private static func mapKnownSupabasePhrases(_ blob: String) -> String? {
        if blob.contains("invalid login credentials")
            || blob.contains("invalid_grant")
            || blob.contains("invalid email or password")
            || (blob.contains("invalid") && blob.contains("credentials")) {
            return "That email or password doesn’t match our records. Please try again, or create a new account."
        }
        if blob.contains("email not confirmed")
            || blob.contains("signup not allowed")
            || (blob.contains("confirm") && blob.contains("email")) {
            return "Confirm your email first, then try signing in again."
        }
        if blob.contains("user not found")
            || blob.contains("no user")
            || blob.contains("email address not registered")
            || blob.contains("user does not exist") {
            return "We couldn’t find an account with that email."
        }
        if blob.contains("too many requests") || blob.contains("rate limit") {
            return "Too many attempts. Wait a moment, then try again."
        }
        if blob.contains("network")
            || blob.contains("internet connection appears to be offline")
            || blob.contains("connection")
            || blob.contains("timed out")
            || blob.contains("could not connect")
            || blob.contains("host unreachable") {
            return "Connection problem. Check your internet and try again."
        }
        return nil
    }
}
