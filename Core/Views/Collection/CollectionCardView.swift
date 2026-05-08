import Foundation
import SwiftUI

struct CollectionCardView: View {
    let collection: Collection

    var body: some View {
        VStack {
            ScrollView {
                //Show the collection's image
                Rectangle().fill(Color(.systemGray6))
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
