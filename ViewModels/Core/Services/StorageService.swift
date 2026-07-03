//
//  StorageService.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/8/26.
//

import Foundation
import Supabase
import Storage

/// Handles photo upload/download against Supabase Storage buckets.
///
/// Buckets:
/// - `mood-boards` (public) — inspiration images
/// - `fabric-swatches` (public) — fabric swatch photos
/// - `fitting-photos` (private) — fitting session photos
/// - `sketches` (private) — design sketches
final class StorageService: Sendable {

    static let shared = StorageService()
    private init() {}

    // MARK: - Bucket Names

    enum Bucket: String, Sendable {
        case moodBoards = "mood-boards"
        case fabricSwatches = "fabric-swatches"
        case fittingPhotos = "fitting-photos"
        case sketches = "sketches"

        var isPublic: Bool {
            switch self {
            case .moodBoards, .fabricSwatches: return true
            case .fittingPhotos, .sketches: return false
            }
        }
    }

    // MARK: - Upload

    /// Uploads JPEG data to a Storage bucket and returns the URL string.
    /// - For public buckets: returns the permanent public URL.
    /// - For private buckets: returns a signed URL valid for 1 hour.
    func uploadPhoto(
        bucket: Bucket,
        path: String,
        data: Data,
        contentType: String = "image/jpeg"
    ) async throws -> String {
        try await supabase.storage
            .from(bucket.rawValue)
            .upload(
                path: path,
                file: data,
                options: FileOptions(contentType: contentType, upsert: true)
            )

        if bucket.isPublic {
            let publicURL = try supabase.storage
                .from(bucket.rawValue)
                .getPublicURL(path: path)
            return publicURL.absoluteString
        } else {
            let signedURL = try await supabase.storage
                .from(bucket.rawValue)
                .createSignedURL(path: path, expiresIn: 3600)
            return signedURL.absoluteString
        }
    }

    // MARK: - Get URL

    /// Returns a fresh signed URL for a private bucket, or public URL for public buckets.
    func getURL(bucket: Bucket, path: String) async throws -> URL {
        if bucket.isPublic {
            return try supabase.storage
                .from(bucket.rawValue)
                .getPublicURL(path: path)
        } else {
            return try await supabase.storage
                .from(bucket.rawValue)
                .createSignedURL(path: path, expiresIn: 3600)
        }
    }

    // MARK: - Download

    /// Downloads file data from a Storage bucket.
    func downloadPhoto(bucket: Bucket, path: String) async throws -> Data {
        try await supabase.storage
            .from(bucket.rawValue)
            .download(path: path)
    }

    // MARK: - Delete

    func deletePhoto(bucket: Bucket, path: String) async throws {
        try await supabase.storage
            .from(bucket.rawValue)
            .remove(paths: [path])
    }

    /// Returns a URL suitable for fetching a sketch (e.g. ``AsyncImage``, ``URLSession``).
    /// When ``Media/caption`` holds the sketches-bucket storage path (set on upload), builds a fresh signed URL.
    func displayURL(forSketchMedia media: Media) async throws -> URL {
        guard media.type == .sketch else {
            guard let u = URL(string: media.url) else {
                throw StorageServiceError.invalidMediaURL
            }
            return u
        }

        let path = media.caption?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !path.isEmpty {
            return try await getURL(bucket: .sketches, path: path)
        }
        guard let u = URL(string: media.url) else {
            throw StorageServiceError.invalidMediaURL
        }
        return u
    }

    /// Returns a URL suitable for fetching a fitting photo (private bucket; path in ``Media/caption``).
    func displayURL(forFittingMedia media: Media) async throws -> URL {
        let path = media.caption?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !path.isEmpty {
            return try await getURL(bucket: .fittingPhotos, path: path)
        }
        guard let u = URL(string: media.url) else {
            throw StorageServiceError.invalidMediaURL
        }
        return u
    }

    /// Refreshes signed/public URLs for carousel display after fetch.
    func resolveDisplayURL(for media: Media) async throws -> URL {
        switch media.type {
        case .sketch:
            return try await displayURL(forSketchMedia: media)
        case .photo, .video:
            return try await displayURL(forFittingMedia: media)
        case .moodboard:
            return try await displayURL(forMoodboardMedia: media)
        }
    }

    func displayURL(forMoodboardMedia media: Media) async throws -> URL {
        let rawCaption = media.caption?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let path: String
        if rawCaption.hasPrefix("{"),
           let data = rawCaption.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let storedPath = json["path"] as? String,
           !storedPath.isEmpty {
            path = storedPath
        } else if !rawCaption.isEmpty {
            path = rawCaption
        } else {
            path = ""
        }

        if !path.isEmpty {
            return try await getURL(bucket: .moodBoards, path: path)
        }
        if let u = URL(string: media.url) { return u }
        throw StorageServiceError.invalidMediaURL
    }

    enum StorageServiceError: Error {
        case invalidMediaURL
    }

    // MARK: - Helpers

    /// Generates a unique storage path for an upload.
    /// Format: `{userId}/{collectionId}/{uuid}.jpg`
    static func storagePath(
        userId: UUID,
        collectionId: UUID,
        fileExtension: String = "jpg"
    ) -> String {
        "\(userId.uuidString)/\(collectionId.uuidString)/\(UUID().uuidString).\(fileExtension)"
    }
}
