//
//  StoryViewModel.swift
//  Atelier
//

import Foundation
import SwiftUI
import UIKit

@Observable
final class StoryViewModel {
    var items: [MoodboardPhotos] = []
    var error: String?
    var isUploading = false

    private var loadGeneration = 0

    func load(collectionId: UUID) async {
        let generation = await MainActor.run {
            loadGeneration += 1
            return loadGeneration
        }

        do {
            let media = try await DatabaseService.shared.fetchMedia(forCollection: collectionId)
            let moodboardRows = media
                .filter { $0.type == .moodboard }
                .sorted { $0.sortOrder < $1.sortOrder }

            var loaded: [MoodboardPhotos] = []
            for (index, row) in moodboardRows.enumerated() {
                guard let url = try? await StorageService.shared.resolveDisplayURL(for: row) else { continue }
                let (data, response) = try await URLSession.shared.data(from: url)
                guard (response as? HTTPURLResponse)?.statusCode ?? 200 < 400,
                      let uiImage = UIImage(data: data)
                else { continue }

                let layout = MoodboardLayout.decode(from: row.caption)
                let stagger = CGFloat(index)
                let position = layout?.position ?? CGPoint(
                    x: 120 + stagger * 28,
                    y: 140 + stagger * 22
                )
                loaded.append(
                    MoodboardPhotos(
                        id: row.id,
                        storagePath: layout?.path ?? row.caption,
                        image: Image(uiImage: uiImage),
                        position: position,
                        scale: layout?.scale ?? 1,
                        rotation: layout?.rotation ?? .zero
                    )
                )
            }

            await MainActor.run {
                guard generation == loadGeneration else { return }
                let pendingUploads = items.filter { $0.storagePath == nil }
                items = loaded + pendingUploads
                error = nil
            }
        } catch let loadError {
            logError(loadError, context: "load moodboard")
            guard loadError.shouldPresentToUser else { return }
            await MainActor.run {
                guard generation == loadGeneration else { return }
                error = loadError.localizedDescription
                items = []
            }
        }
    }

    func upload(
        image: UIImage,
        collectionId: UUID,
        userId: UUID,
        position: CGPoint
    ) async {
        guard let jpeg = image.jpegData(compressionQuality: 0.88) else {
            await MainActor.run {
                error = "Couldn’t read that image."
            }
            return
        }

        let placeholderId = UUID()
        await MainActor.run {
            isUploading = true
            items.append(
                MoodboardPhotos(
                    id: placeholderId,
                    image: Image(uiImage: image),
                    position: position
                )
            )
        }

        let path = StorageService.storagePath(userId: userId, collectionId: collectionId)
        do {
            let urlString = try await StorageService.shared.uploadPhoto(
                bucket: .moodBoards,
                path: path,
                data: jpeg
            )
            let existing = try await DatabaseService.shared.fetchMedia(forCollection: collectionId)
            let nextOrder = (existing.filter { $0.type == .moodboard }.map(\.sortOrder).max() ?? -1) + 1
            let caption = MoodboardLayout(path: path, position: position).encode()

            let row = Media(
                id: UUID(),
                collectionId: collectionId,
                lookId: nil,
                type: .moodboard,
                url: urlString,
                caption: caption,
                sortOrder: nextOrder,
                uploadedBy: userId,
                createdAt: Date()
            )
            let saved = try await DatabaseService.shared.createMedia(row)

            await MainActor.run {
                if let index = items.firstIndex(where: { $0.id == placeholderId }) {
                    let draft = items[index]
                    items[index] = MoodboardPhotos(
                        id: saved.id,
                        storagePath: path,
                        image: draft.image,
                        position: draft.position,
                        scale: draft.scale,
                        rotation: draft.rotation
                    )
                }
                isUploading = false
                error = nil
            }
        } catch let uploadError {
            logError(uploadError, context: "upload moodboard")
            await MainActor.run {
                items.removeAll { $0.id == placeholderId }
                isUploading = false
            }
            guard uploadError.shouldPresentToUser else { return }
            await MainActor.run {
                error = uploadError.localizedDescription
            }
        }
    }

    func delete(item: MoodboardPhotos, collectionId: UUID) async {
        await MainActor.run {
            items.removeAll { $0.id == item.id }
        }

        guard let path = item.storagePath?.trimmingCharacters(in: .whitespacesAndNewlines),
              !path.isEmpty
        else { return }

        do {
            try await StorageService.shared.deletePhoto(bucket: .moodBoards, path: path)
            try await DatabaseService.shared.deleteMedia(id: item.id)
        } catch let deleteError {
            logError(deleteError, context: "delete moodboard")
            guard deleteError.shouldPresentToUser else { return }
            await MainActor.run {
                error = deleteError.localizedDescription
            }
            await load(collectionId: collectionId)
        }
    }

    func persistLayout(for item: MoodboardPhotos, collectionId: UUID) async {
        guard let path = item.storagePath else { return }
        let caption = MoodboardLayout(
            path: path,
            position: item.position,
            scale: item.scale,
            rotation: item.rotation
        ).encode()

        do {
            try await DatabaseService.shared.updateMediaCaption(id: item.id, caption: caption)
        } catch let layoutError {
            logError(layoutError, context: "save moodboard layout")
            guard layoutError.shouldPresentToUser else { return }
            await MainActor.run {
                error = layoutError.localizedDescription
            }
        }
    }

    private func logError(_ error: Error, context: String) {
        #if DEBUG
        print("StoryViewModel \(context) failed:", error)
        #endif
    }
}

private struct MoodboardLayout: Codable {
    let path: String
    let x: Double
    let y: Double
    let scale: Double
    let rotationDegrees: Double

    init(path: String, position: CGPoint, scale: CGFloat = 1, rotation: Angle = .zero) {
        self.path = path
        self.x = position.x
        self.y = position.y
        self.scale = scale
        self.rotationDegrees = rotation.degrees
    }

    var position: CGPoint { CGPoint(x: x, y: y) }
    var rotation: Angle { .degrees(rotationDegrees) }

    func encode() -> String {
        guard let data = try? JSONEncoder().encode(self),
              let json = String(data: data, encoding: .utf8)
        else { return path }
        return json
    }

    static func decode(from caption: String?) -> MoodboardLayout? {
        guard let caption, !caption.isEmpty else { return nil }
        if caption.hasPrefix("{"),
           let data = caption.data(using: .utf8),
           let layout = try? JSONDecoder().decode(MoodboardLayout.self, from: data) {
            return layout
        }
        return MoodboardLayout(path: caption, position: CGPoint(x: 120, y: 140))
    }
}
