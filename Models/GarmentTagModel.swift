//
//  GarmentTagModel.swift
//  Atelier
//
//  Created by Emily Her on 4/28/26.
//

import SwiftUI

struct GarmentTagModel: View {

    private let garments = [
        "Blazer", "Sweater", "Jeans", "Jacket", "Blouse", "Hoodie", "T-shirt", "Polo",
        "Cargo", "Skirt", "Dress", "Sweatpants", "Leggings", "Shorts"
    ]

    @State private var searchText = ""
    @State private var selectedGarments: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            searchField

            List {
                ForEach(sortedGarments(), id: \.self) { garment in
                    garmentRow(garment)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .listRowSpacing(6)
            .environment(\.defaultMinListRowHeight, 42)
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

    @ViewBuilder
    private func garmentRow(_ garment: String) -> some View {
        let selected = selectedGarments.contains(garment)
        HStack(spacing: 10) {
            Text(garment)
                .font(.system(size: 15, weight: .medium, design: .default))
                .foregroundStyle(selected ? Color.white : DesignRailPalette.ink)

            Spacer(minLength: 8)

            if selected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.95))
                    .symbolRenderingMode(.hierarchical)
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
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
        if selectedGarments.contains(garment) {
            selectedGarments.removeAll { $0 == garment }
        } else {
            selectedGarments.append(garment)
        }
    }

    private func doSearch(for garment: String) -> [String] {
        let lowered = garment.lowercased()
        return garments.filter { $0.lowercased().contains(lowered) }
    }

    private func sortedGarments() -> [String] {
        let base = searchText.isEmpty ? garments : doSearch(for: searchText)
        let selected = base.filter { selectedGarments.contains($0) }
        let unselected = base.filter { !selectedGarments.contains($0) }
        return selected + unselected
    }
}

#Preview {
    GarmentTagModel()
        .frame(height: 280)
        .padding()
}
