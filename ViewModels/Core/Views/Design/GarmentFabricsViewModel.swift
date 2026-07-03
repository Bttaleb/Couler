import Foundation
import SwiftUI

@Observable
final class GarmentFabricsViewModel {
    let garmentId: UUID
    var fabrics: [Fabric] = []
    var isLoading = true
    var error: String?

    init(garmentId: UUID) {
        self.garmentId = garmentId
    }

    func loadFabrics() async {
        isLoading = true
        defer { isLoading = false }
        do {
            fabrics = try await DatabaseService.shared.fetchFabrics(forGarment: garmentId)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
