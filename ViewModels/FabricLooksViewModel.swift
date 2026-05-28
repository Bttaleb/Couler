//
//  FabricLooksViewModel.swift
//  Atelier
//
//  Powers the left rail on the Fabrics screen:
//  a read-only list of looks, each enriched with a sketch thumbnail,
//  a garment count, and a "N linked" count.
//

import Foundation

// MARK: - Row model
//
// One visible row in the Fabrics rail.
// It's a *view-model* type: it combines pieces from multiple tables
// (looks + media + garments + fabric_links) into a single shape
// the view can render without doing any math of its own.


struct FabricLookRow: Identifiable, Hashable, Sendable {
    let look: Look               // the underlying look (id, name, etc.)
    let thumbnailURL: String?    // Latest `.sketch` media for this look (resolved URL when path is stored in `caption`)
    let garmentCount: Int        // total garments on this look
    let linkedCount: Int         // how many of those have ≥1 fabric link
    
    var id: UUID { look.id }     // Identifiable keyed off the look's id
}

@Observable
final class FabricLooksViewModel {
    let collectionId: UUID
    var rows: [FabricLookRow] = []
    var selectedLookId: UUID? = nil
    var isLoading = true
    var error: String? = nil
    var isPreview = false
    
    init(collectionId: UUID) {
        self.collectionId = collectionId
    }

    func load() async {
        if isPreview { isLoading = false; return }
        isLoading = true
        defer { isLoading = false }
        do {
            let looks = try await DatabaseService.shared.fetchLooks(forCollection: collectionId)
            var built: [FabricLookRow] = []
            for look in looks {
                built.append(try await row(for: look))
            }
            self.rows = built
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    private func row(for look: Look) async throws -> FabricLookRow {
        let media = try await DatabaseService.shared.fetchMedia(forLook: look.id)
        let sketchCandidates = media.filter { $0.type == .sketch }.sorted { $0.sortOrder < $1.sortOrder }
        let sketchURL: String?
        if let sketch = sketchCandidates.last {
            sketchURL = try? await StorageService.shared.displayURL(forSketchMedia: sketch).absoluteString
        } else {
            sketchURL = nil
        }

        let garments = try await DatabaseService.shared.fetchGarments(forLook: look.id)
        
        var linkedCount = 0
        for garment in garments {
            let fabrics = try await DatabaseService.shared.fetchFabrics(forGarment: garment.id)
            if !fabrics.isEmpty {
                linkedCount += 1
            }
        }

        return FabricLookRow(
            look: look,
            thumbnailURL: sketchURL,
            garmentCount: garments.count,
            linkedCount: linkedCount
        )
        
        
        
    }
}
