//
//  GarmentTagView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct GarmentTagView: View {
    /// Garments are persisted per look; pass `nil` until the user selects a look.
    var lookId: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Looks Details")
                .font(.system(size: 24, weight: .bold, design: .default).width(.expanded))
                .foregroundStyle(DesignRailPalette.ink)

            Text("Begin by linking your garments to each look by selecting on all the garments that match you sketch")
                .font(.caption)
                .fontWeight(.light)
                .foregroundStyle(DesignRailPalette.ink.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)

            GarmentTagModel(lookId: lookId)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 120, maxHeight: .infinity, alignment: .top)
                .padding(.top, 4)
        }
        .padding(17)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: DesignRailPalette.cardRadius, style: .continuous)
                .fill(DesignRailPalette.card)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignRailPalette.cardRadius, style: .continuous)
                .stroke(DesignRailPalette.ink.opacity(0.06), lineWidth: 1)
    
        )
    }
}

#Preview {
    GarmentTagView(lookId: UUID())
        .frame(width: 320, height: 360)
        .padding()
}
