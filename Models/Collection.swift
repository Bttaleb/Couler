//
//  Collection.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Rewritten 4/8/26 — Codable struct for Supabase Postgres
//

import Foundation

struct Collection: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var teamId: UUID?
    let userId: UUID
    var name: String
    var season: String?
    var coverColorHex: String?
    var narrative: String?
    var designerName: String?
    var status: Status = .draft
    let createdAt: Date = Date()
    var updatedAt: Date = Date()

    enum Status: String, Codable, CaseIterable, Sendable {
        case draft
        case concept
        case development
        case production
        case delivered
    }

    enum CodingKeys: String, CodingKey {
        case id
        case teamId = "team_id"
        case userId = "user_id"
        case name
        case season
        case narrative
        case designerName = "designer_name"
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case coverColorHex = "cover_color_hex"
    }
}
