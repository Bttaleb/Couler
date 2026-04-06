//
//  FitNote.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftData

@Model
final class FitNote {
    var id: UUID
    var body: String?
    var photoData: Data?
    var status: FitStatus
    var createdAt: Date
    var approval: Approval?
    var garment: Garment?

    init(
        id: UUID = UUID(),
        body: String? = nil,
        photoData: Data? = nil,
        status: FitStatus = .open,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.body = body
        self.photoData = photoData
        self.status = status
        self.createdAt = createdAt
    }

    enum FitStatus: String, Codable {
        case open
        case resolved
    }
}
