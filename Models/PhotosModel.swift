//
//  PhotosModel.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/24/26.
//

import SwiftUI

struct MoodboardPhotos: Identifiable {
    let id: UUID
    var storagePath: String?
    let image: Image
    var position: CGPoint
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero

    init(
        id: UUID = UUID(),
        storagePath: String? = nil,
        image: Image,
        position: CGPoint,
        scale: CGFloat = 1.0,
        rotation: Angle = .zero
    ) {
        self.id = id
        self.storagePath = storagePath
        self.image = image
        self.position = position
        self.scale = scale
        self.rotation = rotation
    }
}

struct UserSketches: Identifiable {
    let id = UUID()
    let image: Image
    var position: CGPoint
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
}
