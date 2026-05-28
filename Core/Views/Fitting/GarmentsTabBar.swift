//
//  GarmentsTabBar.swift
//  Atelier
//
//  Created by Abdallah Hussein on 4/28/26.
//

import SwiftUI

struct GarmentsTabBar: View {
    let garments: [Garment]
    let activeGarmentId: UUID?
    var onSelect: (Garment) -> Void = { _ in }
    
    
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(garments) { garment in
                    GarmentsTab(
                        title: garment.name,
                        isActive: garment.id == activeGarmentId,
                        action: { onSelect(garment) }
                    )
                }
                .padding(.horizontal, 2)
            }
        }
        .padding(.vertical, 2)
    }

    private struct GarmentsTab: View {
    let title: String
    let isActive: Bool
    let action: () -> Void
    
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isActive ? .white : AuthFormColors.ink)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isActive ? AuthFormColors.ink : AuthFormColors.inputFill)
                )
        }
        .buttonStyle(.plain)
    }
    }
}



#Preview() {
    let lookId = UUID()
    let garments = [
        Garment(lookId: lookId, name: "Blazer"),
        Garment(lookId: lookId, name: "Shirt"),
        Garment(lookId: lookId, name: "Trouser")
    ]
    return GarmentsTabBar(
        garments: garments,
        activeGarmentId: garments.first?.id,
        onSelect: { print("Selected:", $0.name) }
    )
    .padding()
    .background(AuthFormColors.page)
}
