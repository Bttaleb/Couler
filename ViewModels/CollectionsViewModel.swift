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
    var searchText: String = ""
    var isLoading = true
    var error: String?

    var filteredCollections: [Collection] {
           if searchText.isEmpty {
               return collections
           } else {
               return collections.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
           }
    }
    
    func loadCollections() async {
        guard let userId else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            self.collections = try await DatabaseService.shared.fetchCollections(userId: userId)
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    @discardableResult
    func createCollection(
        name: String, season: String?, designerName: String?, coverColorHex: String?, userId: UUID
    ) async -> Collection? {
        let newCollection = Collection(
            id: UUID(), userId: userId, name: name, season: season, coverColorHex: coverColorHex,
            designerName: designerName)
        do {
            let saved = try await DatabaseService.shared.createCollection(newCollection)
            print("DEBUG: Created collection '\(name)' for user \(userId)")
            await loadCollections()
            return saved
        } catch {
            guard error.shouldPresentToUser else { return nil }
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
