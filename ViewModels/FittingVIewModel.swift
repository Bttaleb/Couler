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
    /// Latest sketch preview URL per look (for grids such as Final Approval).
    private(set) var lookThumbnailURLByLookId: [UUID: String] = [:]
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
            var fetched = try await DatabaseService.shared.fetchLooks(forCollection: collectionId)
            lookThumbnailURLByLookId = try await fetchSketchThumbnailURLs(for: fetched)
            fetched = try await enrichLooksWithGarmentsAndFabrics(fetched)
            looks = fetched

            if activeLookId == nil {
                activeLookId = looks.first?.id
            } else if looks.first(where: { $0.id == activeLookId }) == nil {
                activeLookId = looks.first?.id
            }

            await applyActiveLookFromEnrichedLooks()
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

    /// Loads garments (+ linked fabrics) and media for whichever Look is currently active.
    private func loadActiveLookData() async {
        guard let lookId = activeLookId else {
            garments = []
            media = []
            fitNotes = []
            return
        }
        if isPreview { return }
        do {
            let loaded = try await garmentsWithLinkedFabrics(forLook: lookId)
            garments = loaded
            if let idx = looks.firstIndex(where: { $0.id == lookId }) {
                looks[idx].garment = loaded
            }

            media = try await DatabaseService.shared.fetchMedia(forLook: lookId)
            if activeGarmentId == nil {
                activeGarmentId = garments.first?.id
            } else if !garments.contains(where: { $0.id == activeGarmentId }) {
                activeGarmentId = garments.first?.id
            }
            await loadActiveGarmentNotes()
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    /// After ``looks`` are enriched server-side, sync ``garments`` / ``media`` / notes for ``activeLookId``.
    private func applyActiveLookFromEnrichedLooks() async {
        guard let lookId = activeLookId else {
            garments = []
            media = []
            fitNotes = []
            return
        }
        if isPreview { return }
        garments = looks.first(where: { $0.id == lookId })?.garment ?? []

        if activeGarmentId == nil {
            activeGarmentId = garments.first?.id
        } else if !garments.contains(where: { $0.id == activeGarmentId }) {
            activeGarmentId = garments.first?.id
        }

        do {
            media = try await DatabaseService.shared.fetchMedia(forLook: lookId)
            await loadActiveGarmentNotes()
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    private func garmentsWithLinkedFabrics(forLook lookId: UUID) async throws -> [Garment] {
        var list = try await DatabaseService.shared.fetchGarments(forLook: lookId)
        for i in list.indices {
            list[i].fabric = try await DatabaseService.shared.fetchFabrics(forGarment: list[i].id)
        }
        return list
    }

    private func enrichLooksWithGarmentsAndFabrics(_ looks: [Look]) async throws -> [Look] {
        var out: [Look] = []
        for var look in looks {
            look.garment = try await garmentsWithLinkedFabrics(forLook: look.id)
            out.append(look)
        }
        return out
    }

    private func fetchSketchThumbnailURLs(for looks: [Look]) async throws -> [UUID: String] {
        var urls: [UUID: String] = [:]
        for look in looks {
            let media = try await DatabaseService.shared.fetchMedia(forLook: look.id)
            let sketches = media.filter { $0.type == .sketch }.sorted { $0.sortOrder < $1.sortOrder }
            guard let sketch = sketches.last else { continue }
            if let absolute = try? await StorageService.shared.displayURL(forSketchMedia: sketch).absoluteString {
                urls[look.id] = absolute
            }
        }
        return urls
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

    /// Updates the active garment's fitting status in memory.
    /// The deployed `garments` table has no `fitting_status` column yet; when you add it in Supabase,
    /// restore `fitting_status` on ``Garment/CodingKeys`` and persist here via ``DatabaseService/updateGarment``.
    func setFittingStatus(_ status: Garment.FittingStatus) async {
        guard var garment = activeGarment else { return }
        garment.fittingStatus = status

        if let idx = garments.firstIndex(where: { $0.id == garment.id }) {
            garments[idx] = garment
        }

        guard let lid = activeLookId,
              let li = looks.firstIndex(where: { $0.id == lid }),
              let gi = looks[li].garment.firstIndex(where: { $0.id == garment.id })
        else { return }

        looks[li].garment[gi] = garment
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
