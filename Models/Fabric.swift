//
// * Defining Fabrics data for/from database *
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftData

@Model
class Fabric {
    
    var id: UUID
    var collection: Collection?
    var name: String
    var material: String
    var weight: FabricWeight?
    var createdAt: Date
    var photoData: [Data]
    var garments: [Garment]
    //supplier, costPerMeter possible
    
    init(id: UUID = UUID(), collection: Collection?, name: String, material: String, weight: FabricWeight? = nil, createdAt: Date = Date(), photoData: [Data] = [], garments: [Garment] = []) {
        self.id = id
        self.name = name
        self.material = material
        self.weight = weight
        self.createdAt = createdAt
        self.photoData = photoData
        self.garments = garments
    }
    
    // enumerated instead of string or int
    enum FabricWeight: String, Codable {
        case light
        case medium
        case heavy
    }
}
