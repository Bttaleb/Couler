//
//  Garment.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Rewritten 4/8/26 — Codable struct for Supabase Postgres
//

import Foundation

struct Garment: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let lookId: UUID
    var type: GarmentType?
    var name: String
    var fitNote: FitNote?
    var fitNotes: [FitNote] = []
    var fittingStatus: FittingStatus = .pending //  overall stauts and pending is the neutral starting state
    var sortOrder: Int?
    let createdAt: Date
    var updatedAt: Date?
    var fabric: [Fabric] = []

    init(
        id: UUID = UUID(),
        lookId: UUID,
        type: GarmentType? = nil,
        name: String,
        fitNote: FitNote? = nil,
        sortOrder: Int? = nil,
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        fabric: [Fabric] = []
    ) {
        self.id = id
        self.lookId = lookId
        self.type = type
        self.name = name
        self.fitNote = fitNote
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.fabric = fabric
    }

    enum GarmentType: String, Codable, CaseIterable, Sendable {
        case top
        case bottom
        case dress
        case accessory
    }
    
    enum FittingStatus: String, Codable ,CaseIterable, Sendable {
        case needsWork = "needs_work"
        case pending
        case approved
    }

    /// Postgres `garments.type` is NOT NULL — use when inserting without an explicit picker value (e.g. Design presets).
    static func inferredType(forDisplayName name: String) -> GarmentType {
        switch name.trimmingCharacters(in: .whitespacesAndNewlines) {
        case "Dress":
            return .dress
        case "Skirt", "Jeans", "Cargo", "Sweatpants", "Leggings", "Shorts":
            return .bottom
        default:
            // Presets like Blazer, Sweater, Jacket, Blouse, Hoodie, T-shirt, Polo — unknown names default safely.
            return .top
        }
    }

    enum FittingStatus: String, Codable ,CaseIterable, Sendable {
        case needsWork = "needs_work"
        case pending
        case approved
    }

    enum CodingKeys: String, CodingKey {
        case id
        case lookId = "look_id"
        case type
        case name
        case fitNotes = "fit_notes"
        case fittingStatus = "fitting_status"
        case sortOrder = "sort_order"
        case fittingStatus = "fitting_status"
        case createdAt = "created_at"
    }
}
