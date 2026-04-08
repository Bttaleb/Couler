//
//  SignOff.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation

struct SignOff: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let collectionId: UUID
    let userId: UUID
    var status: Status
    var signedAt: Date?

    enum Status: String, Codable, CaseIterable, Sendable {
        case pending
        case signed
    }

    enum CodingKeys: String, CodingKey {
        case id
        case collectionId = "collection_id"
        case userId = "user_id"
        case status
        case signedAt = "signed_at"
    }
}
