//
//  Fabric.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Rewritten 4/8/26 — Codable struct for Supabase Postgres
//

import Foundation

struct Fabric: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let userId: UUID
    var name: String
    var material: String
    var weight: FabricWeight
    var imageUrl: String?
    var notes: String?
    let createdAt: Date

    init(
        id: UUID = UUID(),
        userId: UUID,
        name: String,
        material: String,
        weight: FabricWeight,
        imageUrl: String? = nil,
        notes: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.material = material
        self.weight = weight
        self.imageUrl = imageUrl
        self.notes = notes
        self.createdAt = createdAt
    }

    enum FabricWeight: String, Codable, CaseIterable, Sendable {
        case light
        case medium
        case heavy
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case material
        case userId = "user_id"
        case weight
        case imageUrl = "image_url"
        case notes
        case createdAt = "created_at"
    }
}
