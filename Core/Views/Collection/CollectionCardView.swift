import Foundation
import SwiftUI

struct CollectionCardView: View {
    let collection: Collection
    private var coverColor: Color {
        guard let hex = collection.coverColorHex,
            let parsed = Color(swatchARGBHex: hex)
        else {
            return Color(.systemGray6)
        }
        return parsed
    }

    var body: some View {
        VStack {
            ScrollView {
                //Show the collection's image
                Rectangle().fill(coverColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 150)
                Text(collection.name)
                    .fontWeight(.bold)
                    .font(.headline)
                Text(collection.season ?? "")  // Season is an optional, cant pass to Text directly
            }
        }
    }
}
