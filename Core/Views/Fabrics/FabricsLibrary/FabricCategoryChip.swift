//
//  FabricCategoryChip.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/2/26.
//
// indiviual filter pills all wool silk cotton linen leather and weight


import SwiftUI

struct FabricCategoryChip: View {
    let label: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isActive ? .white : AuthFormColors.ink)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isActive ? AuthFormColors.ink : AuthFormColors.inputFill)
                )
        }
        .buttonStyle(.plain)
    }
}


#Preview() {
    HStack(spacing: 8) {
        FabricCategoryChip(label: "All", isActive: true, action: {})
        FabricCategoryChip(label: "Wool", isActive: false, action: {})
        FabricCategoryChip(label: "Silk", isActive: false, action: {})
        FabricCategoryChip(label: "Cotton", isActive: false, action: {})
        FabricCategoryChip(label: "Linen", isActive: false, action: {})
        FabricCategoryChip(label: "Leather", isActive: false, action: {})
    }
    .padding()
}
