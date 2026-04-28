//
//  CollectionsViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation

@Observable
final class CollectionsViewModel {
    var userId: UUID?
    var collections: [Collection] = []
    var isLoading = true
    var error: String?

    func loadCollections() async {
        guard let userId else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            self.collections = try await DatabaseService.shared.fetchCollections(userId: userId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func createCollection(name: String, season: String?, narrative: String?, userId: UUID) async {
        let newCollection = Collection(
            id: UUID(), userId: userId, name: name, season: season, narrative: narrative)
        do {
            _ = try await DatabaseService.shared.createCollection(newCollection)
            print("DEBUG: Created collection '\(name)' for user \(userId)")
            await loadCollections()
        } catch {
            self.error = error.localizedDescription
            print("DEBUG: createCollection FAILED — \(error)")
        }
    }

    func updateCollection(collection: Collection) async {
        do {
            try await DatabaseService.shared.updateCollection(collection)
            await loadCollections()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteCollection(collection: Collection) async {
        do {
            try await DatabaseService.shared.deleteCollection(id: collection.id)
            await loadCollections()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
