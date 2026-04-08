//
//  Team.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

struct Team: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    let createdBy: UUID
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case createdBy = "created_by"
        case createdAt = "created_at"
    }
}
