//
//  FittingConstants.swift
//  Atelier
//

import Foundation

enum FittingConstants {
    static let predefinedNoteAreas = ["Fit issue:", "Proportion:", "Fabric Behavior:"]
    static let noteCharacterLimit = 500
    static let notePersistDebounceMs = 380

    /// UI labels include a trailing colon; Postgres `fit_notes_area_check` expects these without it.
    static func persistedArea(forDisplay display: String) -> String {
        switch display.trimmingCharacters(in: .whitespacesAndNewlines) {
        case "Fit issue:", "Fit issue": return "Fit issue"
        case "Proportion:", "Proportion": return "Proportion"
        case "Fabric Behavior:", "Fabric Behavior": return "Fabric Behavior"
        default:
            let trimmed = display.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.hasSuffix(":") ? String(trimmed.dropLast()) : trimmed
        }
    }

    static func displayArea(forPersisted persisted: String) -> String {
        switch persisted.trimmingCharacters(in: .whitespacesAndNewlines) {
        case "Fit issue": return "Fit issue:"
        case "Proportion": return "Proportion:"
        case "Fabric Behavior": return "Fabric Behavior:"
        default:
            let trimmed = persisted.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.hasSuffix(":") ? trimmed : trimmed + ":"
        }
    }
}
