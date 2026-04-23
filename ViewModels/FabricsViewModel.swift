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
            self.fabrics = try await DatabaseService.shared.fetchFabrics()
        } catch {
            self.error = error.localizedDescription
        }
    }

    @discardableResult
    func createFabric(
        name: String, weight: Fabric.FabricWeight, userId: UUID, material: String, notes: String?
    ) async -> UUID? {
        let newFabric = Fabric(
            userId: userId, name: name, material: material, weight: weight, notes: notes)
        do {
            let created = try await DatabaseService.shared.createFabric(newFabric)
            print("DEBUG: Created fabric '\(name)' for user \(userId)")
            await loadFabric()
            return created.id
        } catch {
            self.error = error.localizedDescription
            print("DEBUG: createFabric FAILED — \(error)")
            return nil
        }
    }

    func updateFabric(fabric: Fabric) async {
        do {
            try await DatabaseService.shared.updateFabric(fabric)
            await loadFabric()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteFabric(fabric: Fabric) async {
        do {
            try await DatabaseService.shared.deleteFabric(id: fabric.id)
            await loadFabric()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
