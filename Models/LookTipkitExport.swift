//
//  LookTipkitExport.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/31/26.
//

import Foundation
import UIKit

struct SavedTipkitExport: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let lookId: UUID
    let lookName: String
    let fileName: String
    let createdAt: Date
}

struct LookTipkitPDFInput: Sendable {
    let collectionName: String
    let look: Look
    let garments: [Garment]
    let notesByGarmentId: [UUID: [FitNote]]
    /// Design-stage sketches for this look, in upload order.
    let sketchImages: [UIImage]
    /// Fitting-room photos for this look, in upload order.
    let fittingImages: [UIImage]
    let exportedBy: String?
    let exportedAt: Date
}
