//
//  Garment.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Rewritten 4/8/26 — Codable struct for Supabase Postgres
//

import Foundation

struct Garment: Codable, Identifiable, Hashable, Sendable {
    let id: UUID = UUID()
    let lookId: UUID
    var type: GarmentType?
    var name: String?
    var fitNote: FitNote?
    var sortOrder: Int?
    let createdAt: Date = Date()
    var updatedAt: Date?
    var fabric: [Fabric] = []

    enum GarmentType: String, Codable, CaseIterable, Sendable {
        case top
        case bottom
        case dress
        case accessory
    }

    enum CodingKeys: String, CodingKey {
        case id
        case lookId = "look_id"
        case type
        case name
        case sortOrder = "sort_order"
        case createdAt = "created_at"
    }
}
