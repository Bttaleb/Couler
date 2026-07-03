import Foundation
import SwiftUI

struct CollectionLibView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var viewModel = CollectionsViewModel()
    @State private var isShowingSheet = false
    @State private var showSignOutConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.collections.isEmpty {
                    EmptyStateView(
                        systemImage: "square.stack.3d.up",
                        title: "No Collections Yet",
                        message: "Tap to create your first collection",
                        buttonLabel: "New Collection",
                        action: { isShowingSheet = true }
                    )
                } else {
                    LazyVGrid(columns: [
                        GridItem(.adaptive(minimum: 150)),
                        GridItem(.adaptive(minimum: 150)),
                    ]) {
                        ForEach(viewModel.collections, id: \.id) { collection in
                            NavigationLink {
                                CollectionDetailView(collection: collection)
                            } label: {
                                CollectionCardView(collection: collection)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("Collections")
            .task {
                viewModel.userId = authManager.currentUserId
                await viewModel.loadCollections()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("+") { isShowingSheet = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        //signout
                        showSignOutConfirm = true
                        Task {
                            await authManager.signOut()
                        }
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                    }
                }
            }.sheet(isPresented: $isShowingSheet) {
                CollectionCreateView(viewModel: viewModel)
            }
        }
    }
}
