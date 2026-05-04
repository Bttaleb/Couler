//
//  FitNote.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Rewritten 4/8/26 — Codable struct for Supabase Postgres
//

import Foundation

struct FitNote: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let lookId: UUID
    let garmentId: UUID
    var area: String
    var note: String
    var status: FitStatus
    var createdBy: UUID?
    let createdAt: Date
    var updatedAt: Date

    enum FitStatus: String, Codable, CaseIterable, Sendable {
        case pending
        case resolved
    }

    enum CodingKeys: String, CodingKey {
        case id
        case lookId = "look_id"
        case garmentId = "garment_id"
        case area
        case note
        case status
        case createdBy = "created_by"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
