//
//  A collection is full of 'Looks'
//  a look is full of garments
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftData

@Model
class Look {
    var id: UUID
    var name: String
    var garments: [Garment]
    
    init(id: UUID = UUID(), name: String, garments: [Garment]) {
        self.id = id
        self.name = name
        self.garments = garments
    }
}
