//
//  FabricsViewModel.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation

@MainActor
@Observable
final class FabricsViewModel {
    var userId: UUID?
    var fabrics: [Fabric] = []
    var isLoading = false
    var error: String?

    init() {}

    private static func defaultFabricsSeedKey(for userId: UUID) -> String {
        "defaultFabricsSeeded.\(DefaultFabrics.catalogVersion).\(userId.uuidString.lowercased())"
    }

    func loadFabric() async {
        guard let userId else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            self.fabrics = try await DatabaseService.shared.fetchFabrics(userId: userId)
            if fabrics.isEmpty {
                await insertDefaultFabricsIfNeeded(for: userId)
            }
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    private func insertDefaultFabricsIfNeeded(for userId: UUID) async {
        let key = Self.defaultFabricsSeedKey(for: userId)
        guard !DefaultFabrics.definitions.isEmpty else { return }

        if UserDefaults.standard.bool(forKey: key) {
            // Thinks defaults were seeded, but fetch is still empty (cleared table, blocked
            // first insert, schema drift, etc.) — drop the flag and try inserts again.
            UserDefaults.standard.removeObject(forKey: key)
        }

        var failures = 0
        for def in DefaultFabrics.definitions {
            let fabric = Fabric(
                userId: userId,
                name: def.name,
                material: def.material,
                weight: def.weight,
                notes: def.notes
            )
            do {
                _ = try await DatabaseService.shared.createFabric(fabric)
            } catch {
                failures += 1
                self.error = error.localizedDescription
#if DEBUG
                print("DEBUG: Default catalog insert FAILED — \(def.name): \(error)")
#endif
            }
        }

        if failures == 0 {
            UserDefaults.standard.set(true, forKey: key)
        }

        do {
            self.fabrics = try await DatabaseService.shared.fetchFabrics(userId: userId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    @discardableResult
    func createFabric(
        name: String, weight: Fabric.FabricWeight, material: String, notes: String?
    ) async -> Bool {
        guard let userId else { return false }
        let newFabric = Fabric(
            userId: userId, name: name, material: material, weight: weight, notes: notes)
        do {
            _ = try await DatabaseService.shared.createFabric(newFabric)
            print("DEBUG: Created fabric '\(name)' for user \(userId)")
            await loadFabric()
            return true
        } catch {
            self.error = error.localizedDescription
            print("DEBUG: createFabric FAILED — \(error)")
            return false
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

    func updateFabricSwatch(id: UUID, hex: String?) async {
        do {
            try await DatabaseService.shared.updateFabricSwatchColor(id: id, hex: hex)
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
