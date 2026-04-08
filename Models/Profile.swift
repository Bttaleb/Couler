//
//  Profile.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

struct Profile: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var fullName: String
    var role: Role
    var avatarUrl: String?
    let createdAt: Date
    var updatedAt: Date

    enum Role: String, Codable, CaseIterable, Sendable {
        case designer
        case admin
    }

    enum CodingKeys: String, CodingKey {
        case id
        case fullName = "full_name"
        case role
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
