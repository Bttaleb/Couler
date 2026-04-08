//
//  Approval.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Rewritten 4/8/26 — Codable struct for Supabase Postgres
//

import Foundation

struct Approval: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let lookId: UUID
    var status: Status
    var reviewerId: UUID?
    var comment: String?
    let createdAt: Date
    var updatedAt: Date

    enum Status: String, Codable, CaseIterable, Sendable {
        case pending
        case approved
        case rejected
    }

    enum CodingKeys: String, CodingKey {
        case id
        case lookId = "look_id"
        case status
        case reviewerId = "reviewer_id"
        case comment
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
