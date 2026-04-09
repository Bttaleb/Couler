//
//  Look.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Rewritten 4/8/26 — Codable struct for Supabase Postgres
//

import Foundation

struct Look: Codable, Identifiable, Hashable, Sendable {
    let id: UUID = UUID()
    let collectionId: UUID
    var name: String
    var sortOrder: Int?
    var stage: Stage = .sketch
    var designerNotes: String?
    let createdAt: Date = Date()
    var updatedAt: Date?
    var garment: [Garment] = []

    enum Stage: String, Codable, CaseIterable, Sendable {
        case sketch
        case pattern
        case sample
        case approved
        case production
        case delivered
    }

    enum CodingKeys: String, CodingKey {
        case id
        case collectionId = "collection_id"
        case name
        case sortOrder = "sort_order"
        case stage
        case designerNotes = "designer_notes"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
