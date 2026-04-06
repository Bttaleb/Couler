//
//  User.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/6/26.
//

import Foundation
import SwiftData

@Model
class User {
    var id: UUID
    var name: String
    var role: Role?
    
    init(id: UUID = UUID(), name: String, role: Role? = nil) {
        self.id = id
        self.name = name
        self.role = role
    }
    
    
    enum Role: String, Codable {
        case admin
        case user
    }
}
