//
//  Approval.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.

//  The sign-off, single authoratative stamp from someone with specified "approval" role

//  "This piece is cleared to move forward"

import Foundation
import SwiftData

@Model
final class Approval {
    
    var id: UUID
    var status: Status
    var createdAt: Date
    var approvedBy: User?
    var fitNote: FitNote?
    var garment: Garment?
    var collection: Collection?
    var fabric: Fabric?
    
    init(id: UUID = UUID(), status: Status = .pending, createdAt: Date = Date()) {
        self.id = id
        self.status = status
        self.createdAt = createdAt
    }
    
    enum Status: String, Codable {
        case pending
        case approved
        case rejected
    }
}
