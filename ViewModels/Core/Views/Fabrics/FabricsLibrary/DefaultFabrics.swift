//
//  DefaultFabrics.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/3/26.
//
//  day 1 fabrics in library

import Foundation

enum DefaultFabrics {

    static let catalogVersion: Int = 1

    struct Definition: Sendable {
        let name: String
        let material: String
        let weight: Fabric.FabricWeight
        let notes: String?
    }

    static let definitions: [Definition] = [
        Definition(name: "Harris Tweed", material: "Wool", weight: .heavy, notes: nil),
        Definition(name: "Silk Charmeuse", material: "Silk", weight: .light, notes: nil),
        


    ]
}
