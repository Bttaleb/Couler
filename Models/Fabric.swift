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
    let collectionId: UUID
    var name: String
    var material: String
    var weight: FabricWeight?
    var imageUrl: String?
    var notes: String?
    let createdAt: Date

    enum FabricWeight: String, Codable, CaseIterable, Sendable {
        case light
        case medium
        case heavy
    }

    enum CodingKeys: String, CodingKey {
        case id
        case collectionId = "collection_id"
        case name
        case material
        case weight
        case imageUrl = "image_url"
        case notes
        case createdAt = "created_at"
    }
}
