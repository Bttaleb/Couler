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
            VStack(alignment: .leading, spacing: 8) {
                Text(collection.name)
                    .font(.largeTitle)
                Text(collection.season ?? "")
                    .foregroundStyle(.secondary)
                Text(collection.narrative ?? "")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()

            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.looks.isEmpty {
                EmptyStateView(
                    systemImage: "tshirt",
                    title: "No Looks Yet",
                    message: "Start building \(collection.name)",
                    buttonLabel: "New Look",
                    action: { isShowingSheet = true }
                )
            } else {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 150)),
                    GridItem(.adaptive(minimum: 150)),
                ]) {
                    ForEach(viewModel.looks, id: \.id) { look in
                        NavigationLink {
                            LooksDetailView(look: look)
                        } label: {
                            Text(look.name)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .navigationTitle(collection.name)
        .task { await viewModel.loadLook() }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("+") { isShowingSheet = true }
            }
        }
        .sheet(isPresented: $isShowingSheet) {
            LookCreateView(viewModel: viewModel)
        }
    }
}
