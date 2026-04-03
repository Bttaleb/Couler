//
// * Defining Fabrics data for/from database *
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation

struct Fabric: Codable, Identifiable {
    
    var id: UUID
    var collectionId: UUID
    var name: String
    var material: String
    var weight: FabricWeight?
    var notes: String?
    var imageUrl: String?
    var createdAt: Date
    
    // enumerated instead of string or int
    enum FabricWeight: String, Codable {
        case light
        case medium
        case heavy
    }
}
