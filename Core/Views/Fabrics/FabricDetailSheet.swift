//
//  FabricDetailSheet.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftUI

struct FabricsDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var fabricWeight: Fabric.FabricWeight = .light
    @State private var material = ""
    var body: some View {
        NavigationStack {
            Form {
                TextField("Name: ", text: $name)
                Picker("Fabric Weight: ", selection: $fabricWeight) {
                    ForEach(Fabric.FabricWeight.allCases, id: \.self) { weight in
                        Text(weight.rawValue).tag(weight)
                    }
                }
            }
        }
    }
}
