//
//  Garment'.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftData

@Model
class Garment {
    var id: UUID
    var type: String
    var collection: Collection?
    
    
    init(id: UUID, type: String) {
        self.id = id
        self.type = type
    }
    
    enum Category: String, Codable {
        case top
        case bottom
        case dress
        case accessory
    }
}
