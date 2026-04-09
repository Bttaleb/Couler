import Foundation

@Observable
final class GarmentsViewModel {
    let looksId: UUID  // Set the garment to a look ID
    var garments: [Garment] = []
    var isLoading = true
    var error: String?

    // init lookId for setting
    init(looksId: UUID) {
        self.looksId = looksId
    }

    func loadGarment() async {
        isLoading = true
        defer { isLoading = false }
        do {
            garments = try await DatabaseService.shared.fetchGarments(forLook: looksId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func createGarment(name: String, looksId: UUID, fabric: [Fabric]) async {
        let newGarment = Garment(lookId: looksId, name: name, fabric: fabric)
        do {
            _ = try await DatabaseService.shared.createGarment(newGarment)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func updateGarment(garments: Garment) async {
        do {
            try await DatabaseService.shared.updateGarment(garments)
            await loadGarment()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteGarment(garments: Garment) async {
        do {
            try await DatabaseService.shared.deleteGarment(id: garments.id)
            await loadGarment()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
