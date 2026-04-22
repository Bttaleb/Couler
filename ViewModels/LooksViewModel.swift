//
//  LooksViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/9/26.
//

import Foundation

@Observable
final class LooksViewModel {
    let collectionId: UUID
    var looks: [Look] = []
    var designerNotes: String?
    var isLoading = true
    var error: String?

    init(collectionId: UUID) {
        self.collectionId = collectionId
    }

    func loadLook() async {
        isLoading = true
        defer { isLoading = false }
        do {
            looks = try await DatabaseService.shared.fetchLooks(forCollection: collectionId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func createLook(name: String, designerNotes: String?) async {
        let newLook = Look(
            collectionId: self.collectionId, name: name, designerNotes: designerNotes)
        do {
            _ = try await DatabaseService.shared.createLook(newLook)
            await loadLook()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func updateLook(looks: Look) async {
        do {
            try await DatabaseService.shared.updateLook(looks)
            await loadLook()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteLook(looks: Look) async {
        do {
            try await DatabaseService.shared.deleteLook(id: looks.id)
            await loadLook()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
