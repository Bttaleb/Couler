//
//  GarmentsFabricCard.swift
//  Atelier
//
//  Created by Abdallah Hussein on 4/28/26.
//

import SwiftUI


struct GarmentsFabricCard: View {
    let fabric: Fabric
    var onchangetapped: () -> Void = {}
    
    
    var body: some View {
        HStack(spacing: 14) {
            swatch
            
            VStack(alignment: .leading, spacing: 3) {
                Text (fabric.name)
                    .font(.headline)
                    .foregroundStyle(AuthFormColors.ink)
                
                Text(metaline)
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted)
                
            }
            
            Spacer(minLength: 0)
            
            Button(action: onchangetapped) {
                Text("Change")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AuthFormColors.ink)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal,16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(AuthFormColors.inputFill)
        )
    }
    
    private var metaline: String {
        "\(fabric.material.capitalized) · \(fabric.weight.rawValue.capitalized) · Linked in Fabric Stage"
    }
    @ViewBuilder
    private var swatch: some View {
        if let hex = fabric.swatchColorHex, let tint = Color(swatchARGBHex: hex) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(tint)
                .frame(width: 44, height: 36)
        } else if let urlString = fabric.imageUrl, let url = URL(string: urlString) {
            AsyncImage(url: url) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                placeholderSwatch
            }
            .frame(width: 44, height: 36)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        } else {
            placeholderSwatch
        }
    }
    
    private var placeholderSwatch: some View{
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(Color(red: 0.55, green: 0.42, blue: 0.32))
            .frame(width: 44, height: 36)
        
    }
}


#Preview {
    GarmentsFabricCard(
        fabric: Fabric(
            userId: UUID(),
            name: "Harris tweed",
            material: "wool",
            weight: .heavy
            ),
        
        onchangetapped: { print("change tapped") }
    )
    .padding(40)
}

