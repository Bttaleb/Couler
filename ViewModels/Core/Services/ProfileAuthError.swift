//
//  ProfileAuthError.swift
//  Atelier
//

import Foundation

enum ProfileAuthError: LocalizedError {
    case invalidEmailAddress
    /// Server or transport failure when invoking `delete-account` Edge Function or finishing cleanup.
    case accountDeletionFailed(String?)
    case passwordConfirmationMismatch
    case passwordTooShort

    var errorDescription: String? {
        switch self {
        case .invalidEmailAddress:
            return "Missing email address for this session. Try signing in again."
        case let .accountDeletionFailed(detail):
            if let detail, !detail.isEmpty {
                return "Could not delete your account (\(detail))."
            }
            return "Could not delete your account. Check network, then confirm the Supabase migration and Edge Function named delete-account are deployed."
        case .passwordConfirmationMismatch:
            return "New password and confirmation don’t match."
        case .passwordTooShort:
            return "Pick a stronger password — at least 6 characters."
        }
    }
}
