//
//  GarmentTagView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct GarmentTagView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Looks Details")
                .font(.system(size: 20, weight: .bold, design: .default).width(.expanded))
                .foregroundStyle(DesignRailPalette.ink)

            Text("Document the process using the tools below")
                .font(.caption)
                .fontWeight(.light)
                .foregroundStyle(DesignRailPalette.ink.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)

            GarmentTagModel()
                .frame(maxWidth: .infinity)
                .frame(minHeight: 120, maxHeight: .infinity, alignment: .top)
                .padding(.top, 4)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: DesignRailPalette.cardRadius, style: .continuous)
                .fill(DesignRailPalette.card)
                .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 2)
        )
    }
}

#Preview {
    GarmentTagView()
        .frame(width: 320, height: 360)
        .padding()
        .background(Color(red: 243 / 255, green: 239 / 255, blue: 229 / 255))
}
