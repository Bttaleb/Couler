//
//  Media.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

struct Media: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let collectionId: UUID
    var lookId: UUID?
    var type: MediaType
    var url: String
    var caption: String?
    var sortOrder: Int
    var uploadedBy: UUID?
    let createdAt: Date

    enum MediaType: String, Codable, CaseIterable, Sendable {
        case photo
        case sketch
        case moodboard
        //added video for fitting room ab
        case video
    }

    enum CodingKeys: String, CodingKey {
        case id
        case collectionId = "collection_id"
        case lookId = "look_id"
        case type
        case url
        case caption
        case sortOrder = "sort_order"
        case uploadedBy = "uploaded_by"
        case createdAt = "created_at"
    }
}
