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
    @State private var notes = ""
    // Pass in a plain stored property of FabViewModel so we can use the CRUD ops. created in the ViewModel
    var viewModel: FabricsViewModel
    var body: some View {
        NavigationStack {
            HStack {
                VStack {
                    //Add Color picker, add photo button, show a square of either the color or photo
                    Text("Something")
                }
                VStack {
                    VStack(alignment: .leading) {
                        Text("Add custom fabric")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(
                            "Import and catalogue your own custom fabrics by following the steps below"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading) {
                        Text("FABRIC NAME")
                            .font(.caption)
                        TextField("", text: $name)
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }
                    VStack(alignment: .leading) {
                        Text("MATERIAL TYPE")
                            .font(.caption)
                        TextField("", text: $material)
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }
                    VStack(alignment: .leading) {
                        Text("NOTES")
                            .font(.caption)
                        TextField("", text: $notes)
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }
                    Picker("Fabric Weight: ", selection: $fabricWeight) {
                        ForEach(Fabric.FabricWeight.allCases, id: \.self) { weight in
                            Text(weight.rawValue).tag(weight)
                        }
                    }
                    Spacer()
                    HStack {
                        Button("Cancel") {
                            dismiss()
                        }
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        Button("+ Add Custom") {
                            Task {
                                await viewModel.createFabric(
                                    name: name, weight: fabricWeight, userId: UUID(),
                                    material: material, notes: notes.isEmpty ? nil : notes)
                                dismiss()
                            }
                        }
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    }
                    .padding(10)
                }
            }
        }
    }
}

#Preview {
    FabricsDetailView(viewModel: FabricsViewModel(userId: UUID()))
}
