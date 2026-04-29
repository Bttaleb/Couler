//
//  PhotosModel.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/24/26.
//

import SwiftUI

struct MoodboardPhotos: Identifiable {
    let id = UUID()
    let image: Image
    var position: CGPoint
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
}

struct UserSketches: Identifiable {
    let id = UUID()
    let image: Image
    var position: CGPoint
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
}
