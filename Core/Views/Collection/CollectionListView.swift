import Foundation
import SwiftUI

struct CollectionListView: View {
    @State private var shouldPresentSheet = false
    @State private var viewModel = CollectionsViewModel()
    @State private var path: [CollectionStep] = []
    @Environment(AuthManager.self) private var authManager
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    var starredText = "Your most important\ncollections, always within reach"
    var collectionsText = "All your collections in one place.\nTap \"+\" to begin a new collection"

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color("coulerCream")
                    .ignoresSafeArea()

                VStack(spacing: 60) {
                    SearchHeaderView()

                    ScrollView {
                        VStack(spacing: 50) {

                            // STARRED SECTION
                            VStack(alignment: .leading, spacing: 25) {
                                HStack {
                                    Text("Starred")
                                        .font(
                                            .system(size: 30, weight: .bold, design: .default)
                                                .width(.expanded))
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                        .font(.system(size: 28))
                                    Spacer()
                                }

                                VStack(spacing: 15) {
                                    Image("emptyFish")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxHeight: 70)

                                    Text(starredText)
                                        .multilineTextAlignment(.center)
                                        .foregroundStyle(.gray)
                                        .font(.system(size: 16))
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .padding(.horizontal, horizontalSizeClass == .compact ? 30 : 60)

                            Spacer(minLength: 125)

                            // COLLECTION SECTION
                            VStack(alignment: .leading, spacing: 25) {
                                HStack {
                                    Text("Collections")
                                        .font(
                                            .system(size: 30, weight: .bold, design: .default)
                                                .width(.expanded))

                                    Spacer()  // Pushes button to right

                                    Button {
                                        withAnimation(.spring()) {
                                            shouldPresentSheet = true
                                        }
                                    } label: {
                                        Image(systemName: "plus.circle")
                                            .font(.system(size: 32))
                                            .tint(.black)
                                    }
                                }

                                if viewModel.isLoading {
                                    ProgressView()
                                        .frame(maxWidth: .infinity)
                                } else if viewModel.collections.isEmpty {
                                    VStack(spacing: 15) {
                                        Image("emptyFish")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(maxHeight: 70)

                                        Text(collectionsText)
                                            .multilineTextAlignment(.center)
                                            .foregroundStyle(.gray)
                                            .font(.system(size: 16))
                                    }
                                    .frame(maxWidth: .infinity)
                                } else {
                                    LazyVGrid(
                                        columns: [
                                            GridItem(.adaptive(minimum: 220), spacing: 20)
                                        ],
                                        spacing: 20
                                    ) {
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
                            .padding(.horizontal, horizontalSizeClass == .compact ? 30 : 60)
                        }
                        .padding(.vertical, 40)
                    }
                }
            }
            .task {
                viewModel.userId = authManager.currentUserId
                await viewModel.loadCollections()
            }
            .sheet(isPresented: $shouldPresentSheet) {
                CollectionCreateView(viewModel: viewModel) {
                    path = .story
                }
            }
            .navigationDestination(for: CollectionStep.self) { step in
                switch step {
                case .story: StoryView(path: $path)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var currentStep = 0
    CollectionListView(currentStep: $currentStep)
        .environment(AuthManager(service: SupabaseAuthService()))
}
