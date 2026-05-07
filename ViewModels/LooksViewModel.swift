//
//  LooksViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/9/26.
//

import Foundation
import Supabase

@Observable
final class LooksViewModel {
    let collectionId: UUID
    var looks: [Look] = []
    var isLoading = true
    var error: String?

    //skip network calls and mutate looks in memory
    //no supabase used
    var isPreview: Bool = false

    init(collectionId: UUID) {
        self.collectionId = collectionId
    }

    func loadLook() async {
        if isPreview {
            isLoading = false
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            looks = try await DatabaseService.shared.fetchLooks(forCollection: collectionId)
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    /// Returns the new look's id on success, nil if the write failed.
    @discardableResult
    func createLook(name: String, designerNotes: String? = nil) async -> UUID? {
        let newLook = Look(
            collectionId: self.collectionId,
            name: name,
            sortOrder: looks.count,
            designerNotes: designerNotes
        )
        if isPreview {
            looks.append(newLook)
            return newLook.id
        }

        do {
            let session = try await supabase.auth.session
            print(
                "DEBUG: creating look uid = \(session.user.id) collectionId = \(self.collectionId)")
            let created = try await DatabaseService.shared.createLook(newLook)
            await loadLook()
            return created.id
        } catch {
            guard error.shouldPresentToUser else { return nil }
            self.error = error.localizedDescription
            return nil
        }
    }

    @discardableResult
    func updateLook(_ look: Look) async -> Bool {
        if isPreview {
            if let idx = looks.firstIndex(where: { $0.id == look.id }) {
                looks[idx] = look
            }
            return true
        }
        do {
            try await DatabaseService.shared.updateLook(look)
            await loadLook()
            return true
        } catch {
            guard error.shouldPresentToUser else { return false }
            self.error = error.localizedDescription
            return false
        }
    }

    @discardableResult
    func deleteLook(_ look: Look) async -> Bool {
        if isPreview {
            looks.removeAll { $0.id == look.id }
            return true
        }
        do {
            try await DatabaseService.shared.deleteLook(id: look.id)
            await loadLook()
            return true
        } catch {
            guard error.shouldPresentToUser else { return false }
            self.error = error.localizedDescription
            return false
        }
    }
}
