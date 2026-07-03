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
import UIKit

@MainActor
@Observable
final class FittingViewModel {
    let collectionId: UUID

    // ── Data loaded from database ──────────────────────────
    var looks: [Look] = []
    private(set) var lookThumbnailURLByLookId: [UUID: String] = [:]
    var garments: [Garment] = []
    var fitNotes: [FitNote] = []
    var media: [Media] = []

    var activeLookId: UUID?
    var activeGarmentId: UUID?

    var isLoading = true
    var error: String?

    var isPreview: Bool = false

    /// Set from Fitting Room (``AuthManager.currentUserId``) for ``fit_notes.created_by``.
    var currentUserId: UUID?

    private var unsyncedPredefinedNoteIds: Set<UUID> = []
    private var predefinedDebouncers: [String: Task<Void, Never>] = [:]
    /// In-memory notes for every garment on the active look (survives tab / look switches before DB round-trip).
    private var notesByGarmentId: [UUID: [FitNote]] = [:]
    private var notesCacheLookId: UUID?

    var activeLook: Look? {
        looks.first { $0.id == activeLookId }
    }

    var activeGarment: Garment? {
        garments.first { $0.id == activeGarmentId }
    }

    /// Fitting-session photos/videos only (excludes design sketches in Approval carousel).
    var fittingSessionMedia: [Media] {
        media.filter { $0.type == .photo || $0.type == .video }
    }

    init(collectionId: UUID) {
        self.collectionId = collectionId
    }

    // MARK: - Load

    func load() async {
        if isPreview {
            isLoading = false
            return
        }
        if let departingId = activeGarmentId {
            syncNotesCache(for: departingId)
            await flushPendingPredefinedFitNotes(for: departingId)
        } else {
            await flushPendingPredefinedFitNotes()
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

    func selectLook(_ look: Look) async {
        if let departingId = activeGarmentId {
            syncNotesCache(for: departingId)
        }
        await flushAllNotesInCache()
        if let departingId = activeGarmentId {
            await flushPendingPredefinedFitNotes(for: departingId)
        }

        let lookChanged = activeLookId != look.id
        activeLookId = look.id
        activeGarmentId = nil

        if lookChanged {
            // Garment ids are globally unique — keep other looks' cached notes after flush above.
            notesCacheLookId = nil
        }
        await loadActiveLookData()
    }

    func selectGarment(_ garment: Garment) async {
        if let departingId = activeGarmentId, departingId != garment.id {
            syncNotesCache(for: departingId)
            await flushPendingPredefinedFitNotes(for: departingId)
        }
        activeGarmentId = garment.id
        await hydrateActiveGarmentNotes()
    }

    /// Read-only helper for Approval — checks in-memory cache first, then active ``fitNotes``.
    func predefinedNoteText(for displayArea: String, garmentId: UUID? = nil) -> String {
        let area = FittingConstants.persistedArea(forDisplay: displayArea)
        let gid = garmentId ?? activeGarmentId
        guard let gid else { return "" }
        if let cached = notesByGarmentId[gid]?.first(where: { $0.area == area })?.note {
            return cached
        }
        return fitNotes.first(where: { $0.area == area && $0.garmentId == gid })?.note ?? ""
    }

    // MARK: - Private load helpers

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

            let rawMedia = try await DatabaseService.shared.fetchMedia(forLook: lookId)
            media = await resolveMediaDisplayURLs(rawMedia)

            if activeGarmentId == nil {
                activeGarmentId = garments.first?.id
            } else if !garments.contains(where: { $0.id == activeGarmentId }) {
                activeGarmentId = garments.first?.id
            }
            await prefetchNotesForActiveLook()
            await hydrateActiveGarmentNotes()
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    private func applyActiveLookFromEnrichedLooks() async {
        guard let lookId = activeLookId else {
            garments = []
            media = []
            fitNotes = []
            notesByGarmentId = [:]
            notesCacheLookId = nil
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
            let rawMedia = try await DatabaseService.shared.fetchMedia(forLook: lookId)
            media = await resolveMediaDisplayURLs(rawMedia)
            await prefetchNotesForActiveLook()
            await hydrateActiveGarmentNotes()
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

    private func resolveMediaDisplayURLs(_ items: [Media]) async -> [Media] {
        var out: [Media] = []
        for var item in items {
            if let url = try? await StorageService.shared.resolveDisplayURL(for: item) {
                item.url = url.absoluteString
            }
            out.append(item)
        }
        return out
    }

    private func prefetchNotesForActiveLook() async {
        guard let lookId = activeLookId, !isPreview else { return }
        do {
            let allNotes = try await DatabaseService.shared.fetchFitNotes(forLook: lookId)
            var grouped: [UUID: [FitNote]] = [:]
            for var note in allNotes {
                note.area = FittingConstants.persistedArea(forDisplay: note.area)
                grouped[note.garmentId, default: []].append(note)
            }
            for (garmentId, rows) in grouped {
                let serverMerged = mergeNotesByArea(rows)
                let cached = notesByGarmentId[garmentId] ?? []
                notesByGarmentId[garmentId] = mergeNotesPreservingUnsynced(
                    server: serverMerged,
                    local: cached
                )
            }
            notesCacheLookId = lookId
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    private func hydrateActiveGarmentNotes() async {
        guard let garmentId = activeGarmentId else {
            fitNotes = []
            return
        }
        if isPreview { return }

        if notesCacheLookId != activeLookId {
            await prefetchNotesForActiveLook()
        }

        fitNotes = notesByGarmentId[garmentId] ?? []
        pruneStaleUnsyncedIds()
    }

    private func syncNotesCache(for garmentId: UUID) {
        let rows = fitNotes.filter { $0.garmentId == garmentId }
        guard !rows.isEmpty else { return }
        var cached = notesByGarmentId[garmentId] ?? []
        let liveIds = Set(rows.map(\.id))
        cached.removeAll { liveIds.contains($0.id) }
        notesByGarmentId[garmentId] = mergeNotesByArea(cached + rows)
    }

    private func mergeNotesByArea(_ notes: [FitNote]) -> [FitNote] {
        var latestById: [UUID: FitNote] = [:]
        for note in notes {
            if let existing = latestById[note.id] {
                latestById[note.id] = note.updatedAt > existing.updatedAt ? note : existing
            } else {
                latestById[note.id] = note
            }
        }
        var latestByArea: [String: FitNote] = [:]
        for note in latestById.values {
            if let existing = latestByArea[note.area] {
                latestByArea[note.area] = note.updatedAt > existing.updatedAt ? note : existing
            } else {
                latestByArea[note.area] = note
            }
        }
        return latestByArea.values.sorted {
            ($0.updatedAt, $0.createdAt) > ($1.updatedAt, $1.createdAt)
        }
    }

    /// Local unsynced drafts win over server rows until insert succeeds.
    private func mergeNotesPreservingUnsynced(server: [FitNote], local: [FitNote]) -> [FitNote] {
        var byId = Dictionary(uniqueKeysWithValues: server.map { ($0.id, $0) })
        for note in local {
            if unsyncedPredefinedNoteIds.contains(note.id) {
                byId[note.id] = note
            } else if let existing = byId[note.id] {
                byId[note.id] = note.updatedAt > existing.updatedAt ? note : existing
            } else {
                byId[note.id] = note
            }
        }
        return mergeNotesByArea(Array(byId.values))
    }

    private func replaceNoteInCache(_ note: FitNote, replacingId: UUID? = nil) {
        var list = notesByGarmentId[note.garmentId] ?? []
        let dropId = replacingId ?? note.id
        list.removeAll { $0.id == dropId }
        if let idx = list.firstIndex(where: { $0.area == note.area && $0.garmentId == note.garmentId }) {
            list[idx] = note
        } else {
            list.insert(note, at: 0)
        }
        notesByGarmentId[note.garmentId] = mergeNotesByArea(list)
        if activeGarmentId == note.garmentId {
            fitNotes = notesByGarmentId[note.garmentId] ?? []
        }
    }

    // MARK: - Predefined notes (upsert + debounce)

    func applyPredefinedNoteDraft(displayArea: String, note: String) {
        let area = FittingConstants.persistedArea(forDisplay: displayArea)
        let clipped = Self.clippedNote(note)
        guard let lookId = activeLookId, let garmentId = activeGarmentId else { return }
        let trimmedEmpty = clipped.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        if let idx = fitNotes.firstIndex(where: {
            $0.area == area && $0.garmentId == garmentId
        }) {
            let id = fitNotes[idx].id

            if trimmedEmpty && unsyncedPredefinedNoteIds.contains(id) {
                let key = predefinedDebounceKey(area: area, garmentId: garmentId)
                unsyncedPredefinedNoteIds.remove(id)
                fitNotes.remove(at: idx)
                notesByGarmentId[garmentId] = notesByGarmentId[garmentId]?.filter { $0.id != id }
                predefinedDebouncers[key]?.cancel()
                predefinedDebouncers.removeValue(forKey: key)
                return
            }

            fitNotes[idx].note = clipped
            fitNotes[idx].updatedAt = Date()
        } else {
            guard !trimmedEmpty else { return }
            let now = Date()
            let row = FitNote(
                id: UUID(),
                lookId: lookId,
                garmentId: garmentId,
                area: area,
                note: clipped,
                status: .pending,
                createdBy: nil,
                createdAt: now,
                updatedAt: now
            )
            unsyncedPredefinedNoteIds.insert(row.id)
            fitNotes.insert(row, at: 0)
        }

        syncNotesCache(for: garmentId)

        guard !isPreview else { return }
        schedulePredefinedFitNotePersist(area: area, garmentId: garmentId)
    }

    func flushPendingPredefinedFitNotes() async {
        guard let gid = activeGarmentId else {
            cancelAllPredefinedDebouncers()
            return
        }
        syncNotesCache(for: gid)
        await flushPendingPredefinedFitNotes(for: gid)
    }

    private func flushPendingFitNotes(for garmentId: UUID) async {
        if isPreview {
            cancelAllPredefinedDebouncers()
            return
        }
        cancelAllPredefinedDebouncers()
        syncNotesCache(for: garmentId)
        let rows = notesByGarmentId[garmentId] ?? fitNotes.filter { $0.garmentId == garmentId }
        for row in rows {
            if FittingConstants.isPredefinedPersistedArea(row.area) {
                await persistPredefinedFitNote(area: row.area, garmentId: garmentId)
            } else {
                await persistCustomFitNote(noteId: row.id, garmentId: garmentId)
            }
        }
    }

    func flushPendingPredefinedFitNotes(for garmentId: UUID) async {
        await flushPendingFitNotes(for: garmentId)
    }

    private func flushAllNotesInCache() async {
        if let activeGarmentId {
            syncNotesCache(for: activeGarmentId)
        }
        var garmentIds = Set(notesByGarmentId.keys)
        if let activeGarmentId {
            garmentIds.insert(activeGarmentId)
        }
        for garmentId in garmentIds.sorted(by: { $0.uuidString < $1.uuidString }) {
            await flushPendingFitNotes(for: garmentId)
        }
    }

    private func reportPersistError(_ error: Error, context: String) {
        guard error.shouldPresentToUser else { return }
        self.error = error.localizedDescription
#if DEBUG
        print("FittingViewModel \(context): \(error)")
#endif
    }

    private static func clippedNote(_ text: String) -> String {
        String(text.prefix(FittingConstants.noteCharacterLimit))
    }

    private func predefinedDebounceKey(area: String, garmentId: UUID) -> String {
        "\(garmentId.uuidString)|\(area)"
    }

    private func cancelAllPredefinedDebouncers() {
        predefinedDebouncers.values.forEach { $0.cancel() }
        predefinedDebouncers.removeAll()
        customDebouncers.values.forEach { $0.cancel() }
        customDebouncers.removeAll()
    }

    private func pruneStaleUnsyncedIds() {
        unsyncedPredefinedNoteIds = unsyncedPredefinedNoteIds.filter { id in
            fitNotes.contains { $0.id == id }
                || notesByGarmentId.values.contains { rows in rows.contains { $0.id == id } }
        }
    }

    private func schedulePredefinedFitNotePersist(area: String, garmentId: UUID) {
        let key = predefinedDebounceKey(area: area, garmentId: garmentId)
        predefinedDebouncers[key]?.cancel()
        predefinedDebouncers[key] = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(FittingConstants.notePersistDebounceMs))
            guard !Task.isCancelled else { return }
            await persistPredefinedFitNote(area: area, garmentId: garmentId)
            predefinedDebouncers.removeValue(forKey: key)
        }
    }

    private func persistPredefinedFitNote(area: String, garmentId: UUID) async {
        guard !isPreview else { return }
        let draft = (notesByGarmentId[garmentId] ?? fitNotes).first(where: {
            $0.area == area && $0.garmentId == garmentId
        })
        guard let draft else { return }

        let trimmedEmpty = draft.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if trimmedEmpty {
            unsyncedPredefinedNoteIds.remove(draft.id)
            notesByGarmentId[garmentId] = notesByGarmentId[garmentId]?.filter { $0.id != draft.id }
            if activeGarmentId == garmentId {
                fitNotes = notesByGarmentId[garmentId] ?? []
            }
            return
        }

        let lookId = draft.lookId
        let updatedAt = Date()
        let createdBy = draft.createdBy ?? currentUserId

        do {
            let saved = try await DatabaseService.shared.saveFitNote(
                lookId: lookId,
                garmentId: garmentId,
                area: area,
                note: draft.note,
                status: draft.status,
                createdBy: createdBy,
                updatedAt: updatedAt
            )
            unsyncedPredefinedNoteIds.remove(draft.id)
            replaceNoteInCache(saved, replacingId: draft.id)
            error = nil
        } catch {
            reportPersistError(error, context: "persist note \(area)")
        }
    }

    // MARK: - Custom notes

    func customNotes(for garmentId: UUID? = nil) -> [FitNote] {
        let gid = garmentId ?? activeGarmentId
        guard let gid else { return [] }
        let cached = notesByGarmentId[gid] ?? []
        let activeRows = gid == activeGarmentId
            ? fitNotes.filter { $0.garmentId == gid }
            : []
        return mergeNotesByArea(cached + activeRows)
            .filter { !FittingConstants.isPredefinedPersistedArea($0.area) }
            .filter { note in
                !note.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    || unsyncedPredefinedNoteIds.contains(note.id)
            }
    }

    func addCustomNote() {
        guard let lookId = activeLookId, let garmentId = activeGarmentId else { return }
        let hasEmptyDraft = customNotes(for: garmentId).contains { note in
            unsyncedPredefinedNoteIds.contains(note.id)
                && note.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        guard !hasEmptyDraft else { return }
        let id = UUID()
        let now = Date()
        let row = FitNote(
            id: id,
            lookId: lookId,
            garmentId: garmentId,
            area: FittingConstants.internalCustomArea(id: id),
            note: "",
            status: .pending,
            createdBy: nil,
            createdAt: now,
            updatedAt: now
        )
        unsyncedPredefinedNoteIds.insert(id)
        fitNotes.insert(row, at: 0)
        syncNotesCache(for: garmentId)
    }

    func applyCustomNoteDraft(noteId: UUID, title: String, note: String) {
        guard activeGarmentId != nil else { return }
        guard let idx = fitNotes.firstIndex(where: { $0.id == noteId }) else { return }
        let garmentId = fitNotes[idx].garmentId
        let clippedNote = Self.clippedNote(note)
        let clippedTitle = String(title.prefix(FittingConstants.customTitleCharacterLimit))
            .trimmingCharacters(in: .whitespacesAndNewlines)

        var newArea = fitNotes[idx].area
        if !clippedTitle.isEmpty {
            newArea = clippedTitle
        }
        if FittingConstants.isPredefinedPersistedArea(newArea) {
            error = "That title is reserved for a standard note field."
            return
        }

        fitNotes[idx].note = clippedNote
        fitNotes[idx].area = newArea
        fitNotes[idx].updatedAt = Date()
        syncNotesCache(for: garmentId)
        error = nil

        guard !isPreview else { return }
        let bodyNonEmpty = !clippedNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if bodyNonEmpty || !unsyncedPredefinedNoteIds.contains(noteId) {
            scheduleCustomFitNotePersist(noteId: noteId, garmentId: garmentId)
        }
    }

    func removeCustomNote(noteId: UUID) async {
        customDebouncers[noteId]?.cancel()
        customDebouncers.removeValue(forKey: noteId)
        guard let idx = fitNotes.firstIndex(where: { $0.id == noteId }) else { return }
        let note = fitNotes[idx]
        let wasUnsynced = unsyncedPredefinedNoteIds.contains(noteId)
        unsyncedPredefinedNoteIds.remove(noteId)
        fitNotes.remove(at: idx)
        notesByGarmentId[note.garmentId] = notesByGarmentId[note.garmentId]?.filter { $0.id != noteId }
        guard !isPreview, !wasUnsynced else { return }
        do {
            try await DatabaseService.shared.deleteFitNote(id: note.id)
        } catch {
            reportPersistError(error, context: "delete custom note")
        }
    }

    private var customDebouncers: [UUID: Task<Void, Never>] = [:]

    private func scheduleCustomFitNotePersist(noteId: UUID, garmentId: UUID) {
        customDebouncers[noteId]?.cancel()
        customDebouncers[noteId] = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(FittingConstants.notePersistDebounceMs))
            guard !Task.isCancelled else { return }
            await persistCustomFitNote(noteId: noteId, garmentId: garmentId)
            customDebouncers.removeValue(forKey: noteId)
        }
    }

    private func persistCustomFitNote(noteId: UUID, garmentId: UUID) async {
        guard !isPreview else { return }
        guard var draft = (notesByGarmentId[garmentId] ?? fitNotes).first(where: { $0.id == noteId }) else { return }

        let bodyEmpty = draft.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if bodyEmpty {
            return
        }

        var area = draft.area
        if FittingConstants.isInternalCustomArea(area) {
            area = FittingConstants.defaultCustomNoteTitle
        }
        if FittingConstants.isPredefinedPersistedArea(area) { return }

        let duplicate = (notesByGarmentId[garmentId] ?? []).contains {
            $0.id != noteId && $0.area == area
        }
        if duplicate {
            error = "A note with this title already exists for this garment."
            return
        }

        draft.area = area
        replaceNoteInCache(draft, replacingId: noteId)

        let lookId = draft.lookId
        let updatedAt = Date()
        let createdBy = draft.createdBy ?? currentUserId
        let wasUnsynced = unsyncedPredefinedNoteIds.contains(noteId)

        do {
            if wasUnsynced {
                let saved = try await DatabaseService.shared.saveFitNote(
                    lookId: lookId,
                    garmentId: garmentId,
                    area: area,
                    note: draft.note,
                    status: draft.status,
                    createdBy: createdBy,
                    updatedAt: updatedAt
                )
                unsyncedPredefinedNoteIds.remove(noteId)
                replaceNoteInCache(saved, replacingId: noteId)
            } else {
                try await DatabaseService.shared.updateFitNote(draft)
                replaceNoteInCache(draft)
            }
            error = nil
        } catch {
            reportPersistError(error, context: "persist custom note")
        }
    }

    // MARK: - Fitting status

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

        guard !isPreview else { return }
        do {
            try await DatabaseService.shared.updateGarmentFittingStatus(id: garment.id, status: status)
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    // MARK: - Fitting photos

    func uploadFittingPhotos(_ images: [UIImage], userId: UUID) async {
        guard let lookId = activeLookId, !isPreview else { return }
        for image in images {
            guard let jpeg = image.jpegData(compressionQuality: 0.88) else { continue }
            let path = StorageService.storagePath(userId: userId, collectionId: collectionId)
            do {
                _ = try await StorageService.shared.uploadPhoto(
                    bucket: .fittingPhotos,
                    path: path,
                    data: jpeg
                )
                let displayURL = try await StorageService.shared.getURL(bucket: .fittingPhotos, path: path)
                let existing = try await DatabaseService.shared.fetchMedia(forLook: lookId)
                let nextOrder = (existing.map(\.sortOrder).max() ?? -1) + 1
                let row = Media(
                    id: UUID(),
                    collectionId: collectionId,
                    lookId: lookId,
                    type: .photo,
                    url: displayURL.absoluteString,
                    caption: path,
                    sortOrder: nextOrder,
                    uploadedBy: userId,
                    createdAt: Date()
                )
                _ = try await DatabaseService.shared.createMedia(row)
            } catch {
                guard error.shouldPresentToUser else { return }
                self.error = error.localizedDescription
            }
        }
        do {
            let rawMedia = try await DatabaseService.shared.fetchMedia(forLook: lookId)
            media = await resolveMediaDisplayURLs(rawMedia)
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    // MARK: - Legacy note API (custom notes later)

    @discardableResult
    func addNote(area: String, note: String) async -> FitNote? {
        applyPredefinedNoteDraft(displayArea: area, note: note)
        await flushPendingPredefinedFitNotes()
        return fitNotes.first(where: { $0.area == area && $0.garmentId == activeGarmentId })
    }

    func updateNote(_ note: FitNote) async {
        if isPreview {
            if let idx = fitNotes.firstIndex(where: { $0.id == note.id }) {
                fitNotes[idx] = note
            }
            return
        }
        do {
            try await DatabaseService.shared.updateFitNote(note)
            if let idx = fitNotes.firstIndex(where: { $0.id == note.id }) {
                fitNotes[idx] = note
            }
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    func deleteNote(_ note: FitNote) async {
        if isPreview {
            fitNotes.removeAll { $0.id == note.id }
            return
        }
        do {
            try await DatabaseService.shared.deleteFitNote(id: note.id)
            notesByGarmentId[note.garmentId] = notesByGarmentId[note.garmentId]?.filter { $0.id != note.id }
            await hydrateActiveGarmentNotes()
        } catch {
            guard error.shouldPresentToUser else { return }
            self.error = error.localizedDescription
        }
    }

    // MARK: - Tipkit export

    func garmentsForLook(_ look: Look) -> [Garment] {
        if look.id == activeLookId, !garments.isEmpty { return garments }
        if !look.garment.isEmpty { return look.garment }
        return garments
    }

    func tipkitNotesByGarment(for look: Look) -> [UUID: [FitNote]] {
        var result: [UUID: [FitNote]] = [:]
        for garment in garmentsForLook(look) {
            let rows = notesByGarmentId[garment.id] ?? []
            if !rows.isEmpty {
                result[garment.id] = mergeNotesByArea(rows)
            }
        }
        return result
    }

    func makeTipkitPDFInput(for look: Look, collectionName: String, exportedBy: String?) async -> LookTipkitPDFInput {
        var sketchImages: [UIImage] = []
        var fittingImages: [UIImage] = []

        if !isPreview {
            do {
                let rawMedia = try await DatabaseService.shared.fetchMedia(forLook: look.id)
                let sorted = rawMedia.sorted { $0.sortOrder < $1.sortOrder }
                let resolved = await resolveMediaDisplayURLs(sorted)
                for item in resolved where item.type == .sketch || item.type == .photo {
                    guard let image = await downloadTipkitImage(from: item.url) else { continue }
                    switch item.type {
                    case .sketch:
                        sketchImages.append(image)
                    case .photo:
                        fittingImages.append(image)
                    default:
                        break
                    }
                }
            } catch {
                if error.shouldPresentToUser {
                    self.error = error.localizedDescription
                }
            }
        }

        return LookTipkitPDFInput(
            collectionName: collectionName,
            look: look,
            garments: garmentsForLook(look),
            notesByGarmentId: tipkitNotesByGarment(for: look),
            sketchImages: sketchImages,
            fittingImages: fittingImages,
            exportedBy: exportedBy,
            exportedAt: Date()
        )
    }

    private func downloadTipkitImage(from urlString: String) async -> UIImage? {
        guard let url = URL(string: urlString),
              let (data, response) = try? await URLSession.shared.data(from: url),
              (response as? HTTPURLResponse)?.statusCode ?? 200 < 400,
              let image = UIImage(data: data) else {
            return nil
        }
        return image
    }
}
