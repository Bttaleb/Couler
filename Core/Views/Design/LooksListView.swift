//
//  LooksListView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Left rail of the Design screen the Designs stage.
//
//

import SwiftUI
import TipKit

struct LooksListView: View {
    @Bindable var viewModel: LooksViewModel
    @Binding var selectedLookId: UUID?

    @State var renamingLookId: UUID?
    @State  var draftName: String = ""
    private let deleteLookTip = DesignViewTip()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                Spacer()
            } else {
                List {
                    ForEach(viewModel.looks) { look in
                        row(for: look)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .padding(.top, 8)
                
                TipView(deleteLookTip)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                    .tipBackground(.gray)

                TipView(deleteLookTip)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                    .tipBackground(.gray)
                
                addLookButton
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: DesignRailPalette.cardRadius)
                .fill(DesignRailPalette.card)
                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 4)
        )
        .padding(6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .task {
            await viewModel.loadLook()
            if selectedLookId == nil {
                selectedLookId = viewModel.looks.first?.id
            }
        }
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
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { viewModel.error != nil },
                set: { if !$0 { viewModel.error = nil } }
            )
        ) {
            Button("OK") { viewModel.error = nil }
        } message: {
            Text(viewModel.error ?? "")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SKETCHES\nAND DESIGNS")
                .font(.system(.headline, design: .default).weight(.bold))
                .fontWidth(.expanded)
                .foregroundStyle(DesignRailPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("Begin by uploading drawings to your collection and design your looks")
                .font(.caption).fontWeight(.light)
                .foregroundStyle(DesignRailPalette.ink.opacity(0.55))
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)
    }

    @ViewBuilder
    private func row(for look: Look) -> some View {
        LookRailRow(
            look: look,
            isSelected: selectedLookId == look.id,
            onTap: { selectedLookId = look.id },
            onRename: { startRename(look) },
            onDelete: { Task { await delete(look) } }
        )
        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                deleteLookTip.invalidate(reason: .actionPerformed)
                Task { await delete(look) }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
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
        if let newId = await viewModel.createLook(name: next) {
            selectedLookId = newId
            await DesignViewTip.userAddedLook.donate()
        }
    }

    private func startRename(_ look: Look) {
        draftName = look.name
        renamingLookId = look.id
    }

    private func commitRename() async {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard
            !trimmed.isEmpty,
            let id = renamingLookId,
            var look = viewModel.looks.first(where: { $0.id == id })
        else {
            renamingLookId = nil
            return
        }
        look.name = trimmed
        await viewModel.updateLook(look)
        renamingLookId = nil
    }

    private func delete(_ look: Look) async {
        let wasSelected = selectedLookId == look.id
        let didDelete = await viewModel.deleteLook(look)
        if didDelete, wasSelected {
            selectedLookId = viewModel.looks.first?.id
        }
    }
}

struct LookRailRow: View {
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

enum DesignRailPalette {
    static let page = Color(red: 243 / 255, green: 239 / 255, blue: 229 / 255)
    static let card = Color.white
    static let rowIdle = Color(red: 232 / 255, green: 225 / 255, blue: 210 / 255)
    static let rowActive = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
    static let ink = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)

    static let cardRadius: CGFloat = 16
}

#Preview("Rail") {
    @Previewable @State var selected: UUID? = nil
    let vm = LooksViewModel(collectionId: UUID())
    vm.isPreview = true
    vm.isLoading = false
    return LooksListView(viewModel: vm, selectedLookId: $selected)
        .frame(width: 220, height: 760)

}
