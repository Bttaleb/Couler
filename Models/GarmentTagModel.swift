//
//  GarmentTagModel.swift
//  Atelier
//
//  Created by Emily Her on 4/28/26.
//

import SwiftUI

private enum GarmentTagCatalog {
    static let names = [
        "Blazer", "Sweater", "Jeans", "Jacket", "Blouse", "Hoodie", "T-shirt", "Polo",
        "Cargo", "Skirt", "Dress", "Sweatpants", "Leggings", "Shorts",
    ]
}

struct GarmentTagModel: View {
    /// When nil, tagging is disabled until the user selects a look.
    let lookId: UUID?

    var body: some View {
        Group {
            if let lid = lookId {
                GarmentTagLookBody(lookId: lid)
                    .id(lid)
            } else {
                selectLookPlaceholder
            }
        }
    }

    private var selectLookPlaceholder: some View {
        VStack(spacing: 14) {
            Image(systemName: "rectangle.on.rectangle.dashed")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(DesignRailPalette.ink.opacity(0.35))

            Text("Select a look")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(DesignRailPalette.ink)

            Text("Choose a look on the left to tag garments for that sketch.")
                .font(.caption)
                .fontWeight(.regular)
                .foregroundStyle(DesignRailPalette.ink.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 120)
        .padding(.vertical, 12)
    }
}

// MARK: - Per-look body

private struct GarmentTagLookBody: View {
    @State private var vm: GarmentsViewModel
    @State private var searchText = ""
    @State private var busyGarments: Set<String> = []

    init(lookId: UUID) {
        _vm = State(initialValue: GarmentsViewModel(looksId: lookId))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let err = vm.error, !err.isEmpty {
                Text(err)
                    .font(.caption)
                    .foregroundStyle(.red.opacity(0.9))
            }

            searchField

            ZStack {
                List {
                    ForEach(sortedGarments(), id: \.self) { garment in
                        garmentRow(garment)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .listRowSpacing(6)
                .environment(\.defaultMinListRowHeight, 42)

                if vm.isLoading && vm.garments.isEmpty {
                    ProgressView()
                        .scaleEffect(1.05)
                }
            }
        }
        .task {
            await vm.loadGarment()
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(DesignRailPalette.ink.opacity(0.42))

            TextField("Search for a garment", text: $searchText)
                .font(.system(size: 15, weight: .regular, design: .default))
                .foregroundStyle(DesignRailPalette.ink)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.coulerCream)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(DesignRailPalette.ink.opacity(0.08), lineWidth: 1)
        )
    }

    private func selectedNames() -> Set<String> {
        Set(vm.garments.map(\.name))
    }

    @ViewBuilder
    private func garmentRow(_ garment: String) -> some View {
        let selected = selectedNames().contains(garment)
        let busy = busyGarments.contains(garment)
        HStack(spacing: 10) {
            Text(garment)
                .font(.system(size: 15, weight: .medium, design: .default))
                .foregroundStyle(selected ? Color.white : DesignRailPalette.ink)

            Spacer(minLength: 8)

            if busy {
                ProgressView()
                    .scaleEffect(0.85)
                    .tint(selected ? Color.white.opacity(0.9) : DesignRailPalette.ink.opacity(0.5))
            } else if selected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.95))
                    .symbolRenderingMode(.hierarchical)
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .opacity(busy ? 0.85 : 1)
        .onTapGesture {
            toggle(garment)
        }
        .listRowInsets(EdgeInsets(top: 2, leading: 9, bottom: 2, trailing: 6))
        .listRowSeparator(.hidden)
        .listRowBackground(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(selected ? DesignRailPalette.rowActive : Color.coulerCream)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(
                            DesignRailPalette.ink.opacity(selected ? 0 : 0.07),
                            lineWidth: 1
                        )
                )
        )
    }

    private func toggle(_ garment: String) {
        guard !busyGarments.contains(garment) else { return }
        busyGarments.insert(garment)
        Task { @MainActor in
            defer {
                busyGarments.remove(garment)
            }
            if let existing = vm.garments.first(where: { $0.name == garment }) {
                _ = await vm.deleteGarment(existing)
            } else {
                _ = await vm.createGarment(name: garment, type: nil)
            }
        }
    }

    private func doSearch(for garment: String) -> [String] {
        let lowered = garment.lowercased()
        return GarmentTagCatalog.names.filter { $0.lowercased().contains(lowered) }
    }

    private func sortedGarments() -> [String] {
        let base = searchText.isEmpty ? GarmentTagCatalog.names : doSearch(for: searchText)
        let selected = selectedNames()
        let chosen = base.filter { selected.contains($0) }
        let rest = base.filter { !selected.contains($0) }
        return chosen + rest
    }
}

#Preview("Tagged look") {
    GarmentTagModel(lookId: UUID())
        .frame(height: 280)
        .padding()
}

#Preview("No look selected") {
    GarmentTagModel(lookId: nil)
        .frame(height: 280)
        .padding()
}
