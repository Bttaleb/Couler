import Foundation
import Supabase

@Observable
final class GarmentsViewModel {
    let looksId: UUID  // Set the garment to a look ID
    var garments: [Garment] = []
    var isLoading = true
    var error: String?
    var isPreview: Bool = false

    // init lookId for setting
    init(looksId: UUID) {
        self.looksId = looksId
    }

    func loadGarment() async {
        if isPreview {
            isLoading = false
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            garments = try await DatabaseService.shared.fetchGarments(forLook: looksId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    @discardableResult
    func createGarment(name: String, type: Garment.GarmentType?) async -> UUID? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedType = type ?? Garment.inferredType(forDisplayName: trimmed)
        let newGarment = Garment(
            lookId: self.looksId,
            type: resolvedType,
            name: trimmed.isEmpty ? name : trimmed
        )
        if isPreview {
            garments.append(newGarment)
            return newGarment.id
        }
        do {
            let session = try await supabase.auth.session
            print(
                "DEBUG: creating garment uid = \(session.user.id) lookId = \(self.looksId)")
            let created = try await DatabaseService.shared.createGarment(newGarment)
            await loadGarment()
            return created.id
        } catch {
            self.error = error.localizedDescription
            return nil
        }
    }

    @discardableResult
    func updateGarment(_ garment: Garment) async -> Bool {
        if isPreview {
            if let idx = garments.firstIndex(where: { $0.id == garment.id }) {
                garments[idx] = garment
            }
            return true
        }
        do {
            try await DatabaseService.shared.updateGarment(garment)
            await loadGarment()
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }

    func deleteGarment(_ garment: Garment) async -> Bool {
        do {
            try await DatabaseService.shared.deleteGarment(id: garment.id)
            await loadGarment()
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
}
