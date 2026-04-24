//
//  PhotosModel.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/24/26.
//

import SwiftUI

struct UserPhotos: Identifiable {
    let id = UUID()
    let image: Image
    var position: CGPoint
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
}
