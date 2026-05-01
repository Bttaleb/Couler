//
//  FittingVIewModel.swift
//  Atelier
//
//  The "brain" of the Fitting Room screen. Holds which Look is active,
//  which Garment is active, and the data for both. Talks to
//  DatabaseService (Supabase) for reads/writes.
//

import Foundation
import Supabase

@Observable
final class FittingViewModel {
    let collectionId: UUID

    // ── Data loaded from database ──────────────────────────
    var looks: [Look] = []          // every Look in this collection
    var garments: [Garment] = []    // garments belonging to the active Look
    var fitNotes: [FitNote] = []    // notes for the active Garment
    var media: [Media] = []         // photos/videos for the active Look

    // ── Active selection ───────────────────────────────────
    var activeLookId: UUID?
    var activeGarmentId: UUID?

    // ── UI state ───────────────────────────────────────────
    var isLoading = true
    var error: String?

    /// When true, skips network calls and mutates state in memory.
    /// Used in #Preview blocks so SwiftUI previews don't hit Supabase.
    var isPreview: Bool = false

    // ── Computed properties (no extra storage) ─────────────
    var activeLook: Look? {
        looks.first { $0.id == activeLookId }
    }

    var activeGarment: Garment? {
        garments.first { $0.id == activeGarmentId }
    }

    init(collectionId: UUID) {
        self.collectionId = collectionId
    }

    // ── Load ───────────────────────────────────────────────

    /// Initial page load. Fetches every Look in the collection,
    /// auto-selects the first one, then loads its garments + media.
    func load() async {
        if isPreview {
            isLoading = false
            return
        }
        isLoading = true
        defer { isLoading = false }

        do {
            looks = try await DatabaseService.shared.fetchLooks(forCollection: collectionId)
            if activeLookId == nil {
                activeLookId = looks.first?.id
            }
            await loadActiveLookData()
        } catch {
            self.error = error.localizedDescription
        }
    }

    /// Switches the active Look (called when user taps a Look tab).
    /// Resets the active Garment so the first one in the new Look gets selected.
    func selectLook(_ look: Look) async {
        activeLookId = look.id
        activeGarmentId = nil
        await loadActiveLookData()
    }

    /// Switches the active Garment (called when user taps a Garment tab).
    func selectGarment(_ garment: Garment) async {
        activeGarmentId = garment.id
        await loadActiveGarmentNotes()
    }

    // ── Private helpers ────────────────────────────────────

    /// Loads garments + media for whichever Look is currently active.
    private func loadActiveLookData() async {
        guard let lookId = activeLookId else {
            garments = []
            media = []
            fitNotes = []
            return
        }
        if isPreview { return }
        do {
            garments = try await DatabaseService.shared.fetchGarments(forLook: lookId)
            media = try await DatabaseService.shared.fetchMedia(forLook: lookId)
            if activeGarmentId == nil {
                activeGarmentId = garments.first?.id
            }
            await loadActiveGarmentNotes()
        } catch {
            self.error = error.localizedDescription
        }
    }

    /// Loads fit notes for whichever Garment is currently active.
    /// `fetchFitNotes` returns every note for the Look, so we filter
    /// down to just the active Garment here.
    private func loadActiveGarmentNotes() async {
        guard let lookId = activeLookId else {
            fitNotes = []
            return
        }
        if isPreview { return }
        do {
            let allNotes = try await DatabaseService.shared.fetchFitNotes(forLook: lookId)
            fitNotes = allNotes.filter { $0.garmentId == activeGarmentId }
        } catch {
            self.error = error.localizedDescription
        }
    }

    // ── Actions (filled in as we build views) ──────────────
    // TODO: addNote(area:note:)   — when "+ Add custom note" is tapped
    // TODO: updateNote(_:)        — when an existing note is edited
    // TODO: deleteNote(_:)        — on swipe-to-delete
    // TODO: setFittingStatus(_:)  — when a status pill is tapped
    // TODO: addMedia(...)         — after PHPicker returns
    // TODO: deleteMedia(_:)       — on long-press
}
