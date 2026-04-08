//
//  FabricLink.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

struct FabricLink: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let garmentId: UUID
    let fabricId: UUID
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case garmentId = "garment_id"
        case fabricId = "fabric_id"
        case createdAt = "created_at"
    }
}
