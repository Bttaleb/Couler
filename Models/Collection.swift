//
//  Collection.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftData

@Model
final class Collection {
    var name: String
    var createdAt: Date
    var status: Status = Status.concept
    @Relationship(deleteRule: .cascade)
    var fabrics: [Fabric]
    @Relationship(deleteRule: .cascade)
    var garments: [Garment]
    var season: String
    var approvals: [Approval]
    
    init(name: String, createdAt: Date = Date(), status: Status = Status.concept, fabrics: [Fabric] = [], garments: [Garment] = [], season: String, approvals: [Approval] = []) {
        self.name = name
        self.createdAt = createdAt
        self.status = status
        self.fabrics = fabrics
        self.garments = garments
        self.season = season
        self.approvals = approvals
    }
    
    enum Status: String, Codable {
        case concept
        case development
        case production
        case delivered
    }
}
