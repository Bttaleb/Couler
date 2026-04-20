import Foundation
import SwiftUI

struct CollectionDetailView: View {
    @State private var viewModel: LooksViewModel
    @State private var showingSheet = false
    let collection: Collection

    init(collection: Collection) {
        self.collection = collection
        self._viewModel = State(initialValue: LooksViewModel(collectionId: collection.id))
    }
    var body: some View {

    }
}
