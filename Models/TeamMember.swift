//
//  TeamMember.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

struct TeamMember: Codable, Identifiable, Hashable, Sendable {
    var id: String { "\(teamId)-\(userId)" }

    let teamId: UUID
    let userId: UUID
    var role: Role
    let joinedAt: Date

    enum Role: String, Codable, CaseIterable, Sendable {
        case owner
        case member
    }

    enum CodingKeys: String, CodingKey {
        case teamId = "team_id"
        case userId = "user_id"
        case role
        case joinedAt = "joined_at"
    }
}
