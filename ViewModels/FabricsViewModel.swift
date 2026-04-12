//
//  FabricsViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation

@Observable
final class FabricsViewModel {
    let userId: UUID
    var fabrics: [Fabric] = []
    var isLoading = true
    var error: String?

    init(userId: UUID) {
        self.userId = userId
    }

    func loadFabric() async {
        isLoading = true
        defer { isLoading = false }
        do {
            fabrics = try await DatabaseService.shared.fetchFabrics()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func createFabric(name: String, weight: Fabric.FabricWeight, userId: UUID) async {
        let newFabric = Fabric(name: name, weight: weight, userId: userId)
    }
}
