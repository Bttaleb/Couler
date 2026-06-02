//
//  FittingConstants.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/31/26.
//

import Foundation

enum FittingConstants {
    static let predefinedNoteAreas = ["Fit issue:", "Proportion:", "Fabric Behavior:"]
    static let noteCharacterLimit = 500
    static let customTitleCharacterLimit = 120
    static let notePersistDebounceMs = 380
    static let defaultCustomNoteTitle = "Custom note"
    static let customAreaPrefix = "custom:"

    static var predefinedPersistedAreas: Set<String> {
        Set(predefinedNoteAreas.map { persistedArea(forDisplay: $0) })
    }

    static func isPredefinedPersistedArea(_ area: String) -> Bool {
        predefinedPersistedAreas.contains(persistedArea(forDisplay: area))
    }

    static func isInternalCustomArea(_ area: String) -> Bool {
        area.hasPrefix(customAreaPrefix)
    }

    static func internalCustomArea(id: UUID) -> String {
        "\(customAreaPrefix)\(id.uuidString)"
    }

    /// Title shown in the UI for a persisted ``area`` value.
    static func displayTitle(forPersistedArea area: String) -> String {
        if isInternalCustomArea(area) { return "" }
        return area
    }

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
