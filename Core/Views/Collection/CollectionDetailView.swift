import Foundation
import SwiftUI

struct CollectionDetailView: View {
    @State private var viewModel: LooksViewModel
    @State private var isShowingSheet = false
    let collection: Collection

    init(collection: Collection) {
        self.collection = collection
        self._viewModel = State(initialValue: LooksViewModel(collectionId: collection.id))
    }
    var body: some View {
        ScrollView {
            VStack {
                Text(collection.name)
                    .font(.title)
                Text(collection.season ?? " ")
                Text(collection.narrative ?? "")
            }
            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.looks.isEmpty {
                EmptyStateView(
                    systemImage: "tshirt", title: "No Looks Yet",
                    message: "Start building \(collection.name)", buttonLabel: "New Look",
                    action: { isShowingSheet = true })
            } else {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 150)),
                    GridItem(.adaptive(minimum: 150)),
                ]) {
                    ForEach(viewModel.looks, id: \.id) { look in
                        NavigationLink {
                            LooksDetailView(look: look)
                        } label: {
                            //Whatever the user sees and taps
                            Text(look.name)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
