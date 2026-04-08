//
//  CollectionsViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation

@Observable
final class CollectionsViewModel {
    var collections: [Collection] = []
    var isLoading = true
    var error: String?
    
    func loadCollections() async {
        isLoading = true
        defer { isLoading = false }
        do {
            self.collections = try await DatabaseService.shared.fetchCollections()
        } catch {
            print("Error fetching collections: \(error)")
        }
    }
    
    func createCollection(name: String, season: String, userId: UUID) async {
        let newCollection = Collection(userId: userId, name: name, season: season)
    }
}

