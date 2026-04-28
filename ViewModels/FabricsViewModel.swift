//
//  FabricsViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation

@Observable
final class FabricsViewModel {
    var userId: UUID?
    var fabrics: [Fabric] = []
    var isLoading = true
    var error: String?

    init() {

    }

    func loadFabric() async {
        guard let userId else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            self.fabrics = try await DatabaseService.shared.fetchFabrics(userId: userId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func createFabric(
        name: String, weight: Fabric.FabricWeight, material: String, notes: String?
    ) async {
        guard let userId else { return }
        let newFabric = Fabric(
            userId: userId, name: name, material: material, weight: weight, notes: notes)
        do {
            _ = try await DatabaseService.shared.createFabric(newFabric)
            print("DEBUG: Created fabric '\(name)' for user \(userId)")
            await loadFabric()
        } catch {
            self.error = error.localizedDescription
            print("DEBUG: createFabric FAILED — \(error)")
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
