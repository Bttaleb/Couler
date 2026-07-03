//
//  FabricCreateView.swift
//  Atelier
//
//  Form sheet to add a new custom fabric.
//

import Foundation
import SwiftUI

struct FabricCreateView: View {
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
            && !material.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isSaving
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerSection

            field(label: "Fabric Name", text: $name)
            field(label: "Material Type", text: $material)
            field(label: "Notes (optional)", text: $notes)

            weightPicker

            if let msg = errorMessage {
                Text(msg)
                    .font(.footnote)
                    .foregroundStyle(Color(red: 0.72, green: 0.18, blue: 0.16))
                    .fixedSize(horizontal: false, vertical: true)
            }

            buttonRow
        }
        .padding(18)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AuthFormColors.card)
        .preferredColorScheme(.light)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Add Custom Fabric")
                .font(.title3.weight(.bold))
                .foregroundStyle(AuthFormColors.ink)
                .fontWidth(.expanded)
            Text("Import and catalogue your own custom fabrics by following the steps below")
                .font(.subheadline)
                .foregroundStyle(AuthFormColors.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 2)
    }

    private var weightPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Weight")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AuthFormColors.ink.opacity(0.85))
            HStack(spacing: 6) {
                ForEach(Fabric.FabricWeight.allCases, id: \.self) { w in
                    weightSegment(w)
                }
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AuthFormColors.inputFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.05), lineWidth: 1)
            )
        }
    }

    private func weightSegment(_ weight: Fabric.FabricWeight) -> some View {
        let selected = fabricWeight == weight
        return Button {
            fabricWeight = weight
        } label: {
            Text(weight.rawValue.capitalized)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(selected ? AuthFormColors.ink : AuthFormColors.ink.opacity(0.85))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(selected ? Color.white : Color.clear)
                )
                .shadow(color: selected ? Color.black.opacity(0.06) : .clear, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    private var buttonRow: some View {
        HStack(spacing: 14) {
            Button {
                dismiss()
            } label: {
                Text("Cancel")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuthFormColors.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(AuthFormColors.inputFill))
            }
            .buttonStyle(.plain)

            Button {
                save()
            } label: {
                Text(isSaving ? "Saving…" : "Add Fabric")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule().fill(canSave ? AuthFormColors.ink : AuthFormColors.muted.opacity(0.35))
                    )
            }
            .buttonStyle(.plain)
            .disabled(!canSave)
        }
        .padding(.top, 2)
    }

    private func save() {
        errorMessage = nil
        isSaving = true
        Task {
            let ok = await viewModel.createFabric(
                name: name,
                weight: fabricWeight,
                material: material,
                notes: notes.isEmpty ? nil : notes
            )
            isSaving = false
            if ok {
                dismiss()
            } else {
                errorMessage = viewModel.error ?? "Couldn't save. Try again."
            }
        }
    }

    private func field(label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AuthFormColors.ink.opacity(0.85))
            TextField("", text: text)
                .font(.body)
                .foregroundStyle(AuthFormColors.ink)
                .tint(AuthFormColors.ink)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AuthFormColors.inputFill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.05), lineWidth: 1)
                )
        }
    }
}

#Preview {
    let vm = FabricsViewModel()
    vm.userId = UUID()
    return FabricCreateView(viewModel: vm)
}
