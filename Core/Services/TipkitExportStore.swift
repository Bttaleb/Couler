//
//  TipkitExportStore.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/27/26.
//

import Foundation

// Persists generated look tipkit PDFs on device, scoped per collection.
final class TipkitExportStore: Sendable {
    static let shared = TipkitExportStore()
    private init() {}

    private func collectionDirectory(collectionId: UUID) throws -> URL {
        let base = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let dir = base
            .appendingPathComponent("Couler", isDirectory: true)
            .appendingPathComponent("tipkits", isDirectory: true)
            .appendingPathComponent(collectionId.uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private func indexURL(collectionId: UUID) throws -> URL {
        try collectionDirectory(collectionId: collectionId).appendingPathComponent("index.json")
    }

    func list(collectionId: UUID) -> [SavedTipkitExport] {
        guard let url = try? indexURL(collectionId: collectionId),
              let data = try? Data(contentsOf: url),
              let rows = try? JSONDecoder().decode([SavedTipkitExport].self, from: data)
        else { return [] }
        return rows.sorted { $0.createdAt > $1.createdAt }
    }

    func fileURL(for export: SavedTipkitExport, collectionId: UUID) -> URL? {
        try? collectionDirectory(collectionId: collectionId).appendingPathComponent(export.fileName)
    }

    @discardableResult
    func save(
        pdfData: Data,
        collectionId: UUID,
        collectionName: String,
        look: Look
    ) throws -> SavedTipkitExport {
        let fileName = Self.fileName(collectionName: collectionName, lookName: look.name)
        let fileURL = try collectionDirectory(collectionId: collectionId).appendingPathComponent(fileName)
        try pdfData.write(to: fileURL, options: .atomic)

        let record = SavedTipkitExport(
            id: UUID(),
            lookId: look.id,
            lookName: look.name,
            fileName: fileName,
            createdAt: Date()
        )

        var rows = list(collectionId: collectionId)
        rows.removeAll { $0.lookId == look.id }
        rows.insert(record, at: 0)
        let indexData = try JSONEncoder().encode(rows)
        try indexData.write(to: indexURL(collectionId: collectionId), options: .atomic)
        return record
    }

    static func fileName(collectionName: String, lookName: String) -> String {
        let stamp = ISO8601DateFormatter().string(from: Date())
            .replacingOccurrences(of: ":", with: "-")
        let lookPart = sanitize(lookName)
        if collectionName.isEmpty {
            return "\(lookPart)_tipkit_\(stamp).pdf"
        }
        return "\(sanitize(collectionName))_\(lookPart)_tipkit.pdf"
    }

    private static func sanitize(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = trimmed.unicodeScalars.map { scalar -> Character in
            if CharacterSet.alphanumerics.contains(scalar) { return Character(scalar) }
            return "-"
        }
        let collapsed = String(allowed)
            .replacingOccurrences(of: "--", with: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return collapsed.isEmpty ? "look" : collapsed
    }
}
