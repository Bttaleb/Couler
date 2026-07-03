//
//  FabricCategoryModeToggle.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/2/26.
//
//two pill switcher from material to weight

import SwiftUI

enum FabricCategoryMode: String, CaseIterable {
    case materialType = "Material Type"
    case weight = "Weight"
}

struct FabricCategoryModeToggle: View {
    @Binding var mode: FabricCategoryMode

    var body: some View {
        HStack(spacing: 0) {
            ForEach(FabricCategoryMode.allCases, id: \.self) { m in
                Button {
                    mode = m
                } label: {
                    Text(m.rawValue)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(mode == m ? AuthFormColors.ink : AuthFormColors.muted)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule()
                                .fill(mode == m ? .white : .clear)
                                .shadow(
                                    color: mode == m ? .black.opacity(0.06) : .clear,
                                    radius: 3,
                                    y: 1
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(AuthFormColors.inputFill)
        )
        .frame(maxWidth: 360)
    }
}


#Preview() {
    @Previewable @State var mode: FabricCategoryMode = .materialType
    FabricCategoryModeToggle(mode: $mode)
        .padding()
}
