//
//  FabricCreateView.swift
//  Atelier
//
//  Form sheet to add a new custom fabric.
//

import Foundation
import SwiftUI

struct FabricCreateView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    let viewModel: FabricsViewModel

    @State private var name = ""
    @State private var material = ""
    @State private var notes = ""
    @State private var fabricWeight: Fabric.FabricWeight = .light
    @State private var isSaving = false
    @State private var errorMessage: String? = nil

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && !material.trimmingCharacters(in: .whitespaces).isEmpty
            && !isSaving
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    field(label: "Fabric Name", text: $name)
                    field(label: "Material Type", text: $material)
                    field(label: "Notes (optional)", text: $notes)
                    weightPicker

                    if let msg = errorMessage {
                        Text(msg)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }

                    buttonRow
                }
                .padding(24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("New Fabric")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Add custom fabric")
                .font(.title2)
                .fontWeight(.bold)
            Text("Catalogue your own fabrics by filling in the details below")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var weightPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Weight").foregroundStyle(.coulerGray)
            Picker("Weight", selection: $fabricWeight) {
                ForEach(Fabric.FabricWeight.allCases, id: \.self) { weight in
                    Text(weight.rawValue.capitalized).tag(weight)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var buttonRow: some View {
        HStack(spacing: 16) {
            Button {
                dismiss()
            } label: {
                Text("Cancel")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(Color.black)
                    .background(Color.coulerCream)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Button {
                save()
            } label: {
                Text(isSaving ? "Saving…" : "Add Fabric")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(Color.white)
                    .background(canSave ? Color.black : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!canSave)
        }
    }

    private func save() {
        guard let uid = authManager.currentUserId else {
            errorMessage = "Not logged in"
            return
        }
        errorMessage = nil
        isSaving = true
        Task {
            let newId = await viewModel.createFabric(
                name: name,
                weight: fabricWeight,
                userId: uid,
                material: material,
                notes: notes.isEmpty ? nil : notes
            )
            isSaving = false
            if newId != nil {
                dismiss()
            } else {
                errorMessage = viewModel.error ?? "Couldn't save. Try again."
            }
        }
    }

    private func field(label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).foregroundStyle(.coulerGray)
            TextField("", text: text)
                .padding(15)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.coulerCream))
        }
    }
}

#Preview {
    FabricCreateView(viewModel: FabricsViewModel(userId: UUID()))
        .environment(AuthManager(service: SupabaseAuthService()))
}
