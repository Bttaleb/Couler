//
//  LooksListView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Left rail of the Design screen the Designs stage.
//
//

import SwiftUI

struct LooksListView: View {
    @Bindable var viewModel: LooksViewModel
    @Binding var selectedLookId: UUID?

    @State private var renamingLookId: UUID?
    @State private var draftName: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 8) {
                        ForEach(viewModel.looks) { look in
                            LookRailRow(
                                look: look,
                                isSelected: selectedLookId == look.id,
                                onTap: { selectedLookId = look.id },
                                onRename: { startRename(look) },
                                onDelete: { Task { await delete(look) } }
                            )
                        }

                        addLookButton
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    .padding(.bottom, 16)
                }
            }
        }
        .frame(maxWidth: 220, maxHeight: .infinity, alignment: .topLeading)
        .background(DesignRailPalette.rail)
        .alert(
            "Rename look",
            isPresented: Binding(
                get: { renamingLookId != nil },
                set: { if !$0 { renamingLookId = nil } }
            )
        ) {
            TextField("Name", text: $draftName)
            Button("Save") { Task { await commitRename() } }
            Button("Cancel", role: .cancel) { renamingLookId = nil }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SKETCHES\nAND DESIGNS")
                .font(.system(.title2, design: .default).weight(.heavy))
                .foregroundStyle(DesignRailPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("Begin drawing your collection and design your looks")
                .font(.caption)
                .foregroundStyle(DesignRailPalette.ink.opacity(0.55))
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)
    }

    private var addLookButton: some View {
        Button {
            Task { await addLook() }
        } label: {
            Text("+ Add Look")
                .font(.callout)
                .foregroundStyle(DesignRailPalette.ink.opacity(0.55))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(DesignRailPalette.rowIdle)
                )
        }
        .buttonStyle(.plain)
    }

    private func addLook() async {
        let next = String(format: "Look %02d", viewModel.looks.count + 1)
        await viewModel.createLook(name: next)
        selectedLookId = viewModel.looks.last?.id
    }

    private func startRename(_ look: Look) {
        draftName = look.name
        renamingLookId = look.id
    }

    private func commitRename() async {
        guard
            let id = renamingLookId,
            var look = viewModel.looks.first(where: { $0.id == id })
        else { return }
        look.name = draftName
        await viewModel.updateLook(looks: look)
        renamingLookId = nil
    }

    private func delete(_ look: Look) async {
        await viewModel.deleteLook(looks: look)
        if selectedLookId == look.id {
            selectedLookId = viewModel.looks.first?.id
        }
    }
}

private struct LookRailRow: View {
    let look: Look
    let isSelected: Bool
    let onTap: () -> Void
    let onRename: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 4) {
                Text(look.name)
                    .font(.body.weight(.medium))
                    .foregroundStyle(isSelected ? .white : DesignRailPalette.ink)
                Text(look.stage.rawValue.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(
                        isSelected
                            ? Color.white.opacity(0.55)
                            : DesignRailPalette.ink.opacity(0.5)
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? DesignRailPalette.rowActive : DesignRailPalette.rowIdle)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Rename", systemImage: "pencil", action: onRename)
            Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
        }
    }
}

private enum DesignRailPalette {
    static let rail = Color(red: 243 / 255, green: 239 / 255, blue: 229 / 255)
    static let rowIdle = Color(red: 232 / 255, green: 225 / 255, blue: 210 / 255)
    static let rowActive = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
    static let ink = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
}

#Preview("Populated") {
    @Previewable @State var selected: UUID? = nil
    let vm = LooksViewModel(collectionId: UUID())
    vm.isLoading = false
    let cid = vm.collectionId
    vm.looks = [
        Look(collectionId: cid, name: "Look 01"),
        Look(collectionId: cid, name: "Look 02", stage: .pattern),
        Look(collectionId: cid, name: "Look 03", stage: .sample),
    ]
    return LooksListView(viewModel: vm, selectedLookId: $selected)
        .frame(width: 220, height: 760)
        .onAppear { selected = vm.looks.first?.id }
}

#Preview("Empty") {
    @Previewable @State var selected: UUID? = nil
    let vm = LooksViewModel(collectionId: UUID())
    vm.isLoading = false
    return LooksListView(viewModel: vm, selectedLookId: $selected)
        .frame(width: 220, height: 760)
}
