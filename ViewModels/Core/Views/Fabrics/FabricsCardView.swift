//
//  FabricsCardView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftUI

struct FabricsCardView: View {
    // Take in a fabric property to extract name, material, weight
    let fabric: Fabric
    @State private var notes = ""

    var body: some View {
        VStack {
            if let urlString = fabric.imageUrl, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ProgressView()
                }
            } else {
                Image(systemName: "photo")
                    .frame(maxWidth: .infinity, minHeight: 150)
                    .background(Color(.systemGray5))
            }
            Text(fabric.name)
                .fontWeight(.bold)
                .font(.headline)
            Text(fabric.material)
                .font(.subheadline)
            Text(fabric.weight.rawValue)
                .font(.subheadline)
            TextField("Note (Optional)", text: $notes)
            Spacer()
            HStack {

            }
        }
    }
}

#Preview {
    FabricsCardView(
        fabric: Fabric(
            userId: UUID(), name: "Some Fabric", material: "Wool", weight: .heavy
        ))
}
