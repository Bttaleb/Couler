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
            guard error.shouldPresentToUser else { return }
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
            guard error.shouldPresentToUser else { return }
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
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    // ── Actions ────────────────────────────────────────────

    /// Updates the active garment's fitting status (Needs Work / Pending / Approved).
    /// Persists to Supabase via DatabaseService.updateGarment.
    /// In preview mode, mutates the in-memory `garments` array only.
    func setFittingStatus(_ status: Garment.FittingStatus) async {
        guard var garment = activeGarment else { return }
        garment.fittingStatus = status

        if isPreview {
            if let idx = garments.firstIndex(where: { $0.id == garment.id }) {
                garments[idx] = garment
            }
            return
        }

        do {
            try await DatabaseService.shared.updateGarment(garment)
            await loadActiveLookData()  // refresh garments array
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    /// Creates a new FitNote on the active garment.
    /// Caller provides the area (e.g. "Fit issue:" or a custom title) and note text.
    /// `status` defaults to .pending — caller can update later via updateNote.
    @discardableResult
    func addNote(area: String, note: String) async -> FitNote? {
        guard let lookId = activeLookId, let garmentId = activeGarmentId else { return nil }

        let now = Date()
        let newNote = FitNote(
            id: UUID(),
            lookId: lookId,
            garmentId: garmentId,
            area: area,
            note: note,
            status: .pending,
            createdBy: nil,
            createdAt: now,
            updatedAt: now
        )

        if isPreview {
            fitNotes.append(newNote)
            return newNote
        }

        do {
            let saved = try await DatabaseService.shared.createFitNote(newNote)
            await loadActiveGarmentNotes()
            return saved
        } catch {
            guard error.shouldPresentToUser else { return nil }
            self.error = error.localizedDescription
            return nil
        }
    }

    /// Updates an existing FitNote (e.g. when the designer edits the text or area).
    /// Caller passes a full updated FitNote — easiest is to mutate one from
    /// `fitNotes` and pass it back.
    func updateNote(_ note: FitNote) async {
        if isPreview {
            if let idx = fitNotes.firstIndex(where: { $0.id == note.id }) {
                fitNotes[idx] = note
            }
            return
        }

        do {
            try await DatabaseService.shared.updateFitNote(note)
            await loadActiveGarmentNotes()
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    /// Deletes a FitNote by id.
    func deleteNote(_ note: FitNote) async {
        if isPreview {
            fitNotes.removeAll { $0.id == note.id }
            return
        }

        do {
            try await DatabaseService.shared.deleteFitNote(id: note.id)
            await loadActiveGarmentNotes()
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    // ── TODOs that need StorageService (senior coder territory) ──
    // TODO: addMedia(url:type:lookId:)  — after PHPicker returns + uploads to Supabase Storage
    // TODO: deleteMedia(_:)             — on long-press, also deletes the Storage file
}
