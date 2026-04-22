import Foundation
import SwiftUI

struct CollectionCardView: View {
    let collection: Collection

    var body: some View {
        VStack {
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

#Preview {
    CollectionCardView(
        collection: Collection(
            teamId: UUID(), userId: UUID(), name: "Something", season: "Winter",
            narrative: "I love snow", status: Collection.Status.delivered))
}
