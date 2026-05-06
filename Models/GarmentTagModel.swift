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
        VStack(alignment: .leading, spacing: 8) {
            TextField("Search for a garment", text: $searchText)
                .padding(10)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            List {
                ForEach(sortedGarments(), id: \.self) { garment in
                    HStack {
                        Text(garment)
                            .font(.callout)
                        Spacer()
                        if selectedGarments.contains(garment) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.primary)
                                .symbolRenderingMode(.hierarchical)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        toggle(garment)
                    }
                    .listRowInsets(EdgeInsets(top: 6, leading: 4, bottom: 6, trailing: 8))
                    .listRowSeparator(.visible)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 36)
        }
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
