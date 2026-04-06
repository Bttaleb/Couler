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
    var name: String
    var status: GarmentStatus
    var sizeRange: String?
    var photoData: [Data]
    var sku: String?
    var category: Category
    var collection: Collection?
    @Relationship(deleteRule: .cascade)
    var fitNotes: [FitNote] = []
    var colorway: String?
    var fabrics: [Fabric]
    var approvals: [Approval]

    init(id: UUID = UUID(), name: String, category: Category, collection: Collection? = nil, fitNotes: [FitNote] = [], fabrics: [Fabric] = [], approvals: [Approval] = [], sku: String? = nil, status: GarmentStatus = .concept, photoData: [Data] = []) {
        self.id = id
        self.name = name
        self.status = status
        self.fabrics = fabrics
        self.approvals = approvals
        self.sku = sku
        self.category = category
        self.collection = collection
        self.fitNotes = fitNotes
        self.photoData = photoData
    }
    
    enum Category: String, Codable, CaseIterable {
        case top
        case bottom
        case dress
        case accessory
    }
    
    enum GarmentStatus: String, Codable, CaseIterable {
        case concept
        case pattern
        case sample
        case approved
        case production
        case delivered
    }
}
