//
//  CollectionsViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation

/// All published state is main-thread only so SwiftUI does not warn when Supabase calls resume off the actor.
@MainActor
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

    @discardableResult
    func createCollection(
        name: String, season: String?, narrative: String?, coverColorHex: String?, userId: UUID
    ) async -> Collection? {
        let newCollection = Collection(
            id: UUID(), userId: userId, name: name, season: season, coverColorHex: coverColorHex,
            narrative: narrative)
        do {
            let saved = try await DatabaseService.shared.createCollection(newCollection)
            print("DEBUG: Created collection '\(name)' for user \(userId)")
            await loadCollections()
            return saved
        } catch {
            self.error = error.localizedDescription
            print("DEBUG: createCollection FAILED — \(error)")
            return nil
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
