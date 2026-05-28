//
//  DatabaseService.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation
import Supabase

/// Centralized CRUD operations against Supabase Postgres via PostgREST.
/// All methods are async throws — ViewModels handle errors.
final class DatabaseService: Sendable {

    static let shared = DatabaseService()
    private init() {}

    // MARK: - Collections

    func fetchCollections(userId: UUID) async throws -> [Collection] {
        try await supabase.from("collections")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func createCollection(_ collection: Collection) async throws -> Collection {
        try await supabase.from("collections")
            .insert(collection)
            .select()
            .single()
            .execute()
            .value
    }

    func updateCollection(_ collection: Collection) async throws {
        try await supabase.from("collections")
            .update(collection)
            .eq("id", value: collection.id)
            .execute()
    }

    func deleteCollection(id: UUID) async throws {
        try await supabase.from("collections")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Looks

    func fetchLooks(forCollection collectionId: UUID) async throws -> [Look] {
        try await supabase.from("looks")
            .select()
            .eq("collection_id", value: collectionId)
            .order("sort_order")
            .execute()
            .value
    }

    func createLook(_ look: Look) async throws -> Look {
        try await supabase.from("looks")
            .insert(look)
            .select()
            .single()
            .execute()
            .value
    }

    func updateLook(_ look: Look) async throws {
        try await supabase.from("looks")
            .update(look)
            .eq("id", value: look.id)
            .execute()
    }

    func deleteLook(id: UUID) async throws {
        try await supabase.from("looks")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Garments

    func fetchGarments(forLook lookId: UUID) async throws -> [Garment] {
        try await supabase.from("garments")
            .select()
            .eq("look_id", value: lookId)
            .order("sort_order")
            .execute()
            .value
    }

    func createGarment(_ garment: Garment) async throws -> Garment {
        try await supabase.from("garments")
            .insert(garment)
            .select()
            .single()
            .execute()
            .value
    }

    func updateGarment(_ garment: Garment) async throws {
        try await supabase.from("garments")
            .update(garment)
            .eq("id", value: garment.id)
            .execute()
    }

    func updateGarmentFittingStatus(id: UUID, status: Garment.FittingStatus) async throws {
        let patch = GarmentFittingStatusPatch(fittingStatus: status.rawValue)
        try await supabase.from("garments")
            .update(patch)
            .eq("id", value: id)
            .execute()
    }

    func deleteGarment(id: UUID) async throws {
        try await supabase.from("garments")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Fabrics

    func fetchFabrics(userId: UUID) async throws -> [Fabric] {
        try await supabase.from("fabrics")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func createFabric(_ fabric: Fabric) async throws -> Fabric {
        try await supabase.from("fabrics")
            .insert(fabric)
            .select()
            .single()
            .execute()
            .value
    }

    func updateFabric(_ fabric: Fabric) async throws {
        try await supabase.from("fabrics")
            .update(fabric)
            .eq("id", value: fabric.id)
            .execute()
    }

    /// PATCH `swatch_color_hex` only. Pass `nil` to clear back to photo/default.
    func updateFabricSwatchColor(id: UUID, hex: String?) async throws {
        if let hex {
            try await supabase.from("fabrics")
                .update(FabricSwatchColorSetPatch(swatchColorHex: hex))
                .eq("id", value: id)
                .execute()
        } else {
            try await supabase.from("fabrics")
                .update(FabricSwatchColorClearPatch())
                .eq("id", value: id)
                .execute()
        }
    }

    func deleteFabric(id: UUID) async throws {
        try await supabase.from("fabrics")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Fabric Links (Many-to-Many)

    func linkFabric(garmentId: UUID, fabricId: UUID) async throws {
        let link = FabricLink(
            id: UUID(),
            garmentId: garmentId,
            fabricId: fabricId,
            createdAt: Date()
        )
        try await supabase.from("fabric_links")
            .insert(link)
            .execute()
    }

    func unlinkFabric(garmentId: UUID, fabricId: UUID) async throws {
        try await supabase.from("fabric_links")
            .delete()
            .eq("garment_id", value: garmentId)
            .eq("fabric_id", value: fabricId)
            .execute()
    }

    func fetchFabrics(forGarment garmentId: UUID) async throws -> [Fabric] {
        // Join through fabric_links to get the actual Fabric objects
        let links: [FabricLink] = try await supabase.from("fabric_links")
            .select()
            .eq("garment_id", value: garmentId)
            .execute()
            .value

        guard !links.isEmpty else { return [] }

        let fabricIds = links.map(\.fabricId)
        return try await supabase.from("fabrics")
            .select()
            .in("id", values: fabricIds)
            .execute()
            .value
    }

    // MARK: - Fit Notes

    func fetchFitNote(lookId: UUID, garmentId: UUID, area: String) async throws -> FitNote? {
        let persisted = FittingConstants.persistedArea(forDisplay: area)
        for candidate in Array(Set([persisted, area])) {
            let rows: [FitNote] = try await supabase.from("fit_notes")
                .select()
                .eq("look_id", value: lookId)
                .eq("garment_id", value: garmentId)
                .eq("area", value: candidate)
                .limit(1)
                .execute()
                .value
            if var note = rows.first {
                note.area = persisted
                return note
            }
        }
        return nil
    }

    func fetchFitNotes(forLook lookId: UUID) async throws -> [FitNote] {
        try await supabase.from("fit_notes")
            .select()
            .eq("look_id", value: lookId)
            // Legacy rows may have NULL garment_id; skip them so decode + RLS-backed saves stay reliable.
            .not("garment_id", operator: .is, value: "null")
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    /// Find existing row for ``(look_id, garment_id, area)`` and update, else insert.
    /// Avoids PostgREST upsert — our partial unique index is not ON CONFLICT-compatible.
    func saveFitNote(
        lookId: UUID,
        garmentId: UUID,
        area: String,
        note: String,
        status: FitNote.FitStatus,
        createdBy: UUID?,
        updatedAt: Date
    ) async throws -> FitNote {
        if var existing = try await fetchFitNote(lookId: lookId, garmentId: garmentId, area: area) {
            existing.note = note
            existing.status = status
            existing.updatedAt = updatedAt
            try await updateFitNote(existing)
            return existing
        }

        let row = FitNote(
            id: UUID(),
            lookId: lookId,
            garmentId: garmentId,
            area: area,
            note: note,
            status: status,
            createdBy: createdBy,
            createdAt: updatedAt,
            updatedAt: updatedAt
        )
        do {
            return try await createFitNote(row)
        } catch {
            // Concurrent insert from debounce + flush — update the row that won the race.
            if var raced = try await fetchFitNote(lookId: lookId, garmentId: garmentId, area: area) {
                raced.note = note
                raced.status = status
                raced.updatedAt = updatedAt
                try await updateFitNote(raced)
                return raced
            }
            throw error
        }
    }

    func createFitNote(_ fitNote: FitNote) async throws -> FitNote {
        try await supabase.from("fit_notes")
            .insert(fitNote)
            .select()
            .single()
            .execute()
            .value
    }

    func updateFitNote(_ fitNote: FitNote) async throws {
        let patch = FitNoteRowPatch(
            note: fitNote.note,
            status: fitNote.status.rawValue,
            area: fitNote.area,
            updatedAt: fitNote.updatedAt
        )
        try await supabase.from("fit_notes")
            .update(patch)
            .eq("id", value: fitNote.id)
            .execute()
    }

    func deleteFitNote(id: UUID) async throws {
        try await supabase.from("fit_notes")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Approvals

    func fetchApprovals(forLook lookId: UUID) async throws -> [Approval] {
        try await supabase.from("approvals")
            .select()
            .eq("look_id", value: lookId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func createApproval(_ approval: Approval) async throws -> Approval {
        try await supabase.from("approvals")
            .insert(approval)
            .select()
            .single()
            .execute()
            .value
    }

    func updateApproval(_ approval: Approval) async throws {
        try await supabase.from("approvals")
            .update(approval)
            .eq("id", value: approval.id)
            .execute()
    }

    // MARK: - Sign-Offs

    func fetchSignOffs(forCollection collectionId: UUID) async throws -> [SignOff] {
        try await supabase.from("sign_offs")
            .select()
            .eq("collection_id", value: collectionId)
            .execute()
            .value
    }

    func createSignOff(_ signOff: SignOff) async throws -> SignOff {
        try await supabase.from("sign_offs")
            .insert(signOff)
            .select()
            .single()
            .execute()
            .value
    }

    // MARK: - Media

    func fetchMedia(forCollection collectionId: UUID) async throws -> [Media] {
        try await supabase.from("media")
            .select()
            .eq("collection_id", value: collectionId)
            .order("sort_order")
            .execute()
            .value
    }

    func fetchMedia(forLook lookId: UUID) async throws -> [Media] {
        try await supabase.from("media")
            .select()
            .eq("look_id", value: lookId)
            .order("sort_order")
            .execute()
            .value
    }

    func createMedia(_ media: Media) async throws -> Media {
        try await supabase.from("media")
            .insert(media)
            .select()
            .single()
            .execute()
            .value
    }

    func deleteMedia(id: UUID) async throws {
        try await supabase.from("media")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    func updateMediaCaption(id: UUID, caption: String) async throws {
        try await supabase.from("media")
            .update(["caption": caption])
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Profiles

    func fetchProfile(userId: UUID) async throws -> Profile {
        try await supabase.from("profiles")
            .select()
            .eq("id", value: userId)
            .single()
            .execute()
            .value
    }

    func updateProfile(_ profile: Profile) async throws {
        try await supabase.from("profiles")
            .update(profile)
            .eq("id", value: profile.id)
            .execute()
    }

    // MARK: - Teams

    func fetchTeams() async throws -> [Team] {
        try await supabase.from("teams")
            .select()
            .execute()
            .value
    }

    func createTeam(_ team: Team) async throws -> Team {
        try await supabase.from("teams")
            .insert(team)
            .select()
            .single()
            .execute()
            .value
    }
}

private struct FitNoteRowPatch: Encodable {
    let note: String
    let status: String
    let area: String
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case note
        case status
        case area
        case updatedAt = "updated_at"
    }
}

private struct GarmentFittingStatusPatch: Encodable {
    let fittingStatus: String

    enum CodingKeys: String, CodingKey {
        case fittingStatus = "fitting_status"
    }
}

private struct FabricSwatchColorSetPatch: Encodable {
    let swatchColorHex: String

    enum CodingKeys: String, CodingKey {
        case swatchColorHex = "swatch_color_hex"
    }
}

private struct FabricSwatchColorClearPatch: Encodable {
    enum CodingKeys: String, CodingKey {
        case swatchColorHex = "swatch_color_hex"
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeNil(forKey: .swatchColorHex)
    }
}
