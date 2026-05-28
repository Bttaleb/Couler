import Foundation
import SwiftUI

struct CollectionListView: View {
    @State private var shouldPresentSheet = false
    @State private var navigateToStory = false
    @State private var viewModel = CollectionsViewModel()
    @AppStorage("collection name") private var collectionName = ""
    @AppStorage("designer name") private var designerName = ""
    @AppStorage("season name") private var seasonName = ""

    @Environment(AuthManager.self) private var authManager
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    var starredText = "Your most important\ncollections, always within reach"
    var collectionsText = "All your collections in one place.\nTap \"+\" to begin a new collection"

    var body: some View {
        NavigationStack {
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
                                        columns: [GridItem(.adaptive(minimum: 220), spacing: 20)],
                                        spacing: 20
                                    ) {
                                        ForEach(viewModel.collections, id: \.id) { collection in
                                            CollectionCardView(collection: collection)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, horizontalSizeClass == .compact ? 30 : 60)
                        }
                        .padding(.vertical, 40)
                    }
                }
                .blur(radius: shouldPresentSheet ? 5 : 0)

                // --- RESPONSIVE OVERLAY ---
                if shouldPresentSheet {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture { shouldPresentSheet = false }
                    NewCollectionView(
                        isPresented: $shouldPresentSheet,
                        onBegin: {
                            Task {
                                guard let userId = authManager.currentUserId else { return }
                                let name = collectionName.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !name.isEmpty else { return }
                                _ = await viewModel.createCollection(
                                    name: name,
                                    season: seasonName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? nil : seasonName.trimmingCharacters(in: .whitespacesAndNewlines),
                                    designerName: designerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? nil : designerName.trimmingCharacters(in: .whitespacesAndNewlines),
                                    userId: userId
                                )
                                await MainActor.run {
                                    shouldPresentSheet = false
                                    navigateToStory = true
                                }
                            }
                        },
                        collectionName: "",
                        designerName: "",
                        seasonName: ""
                    )
                    .frame(maxWidth: 900)
                    .frame(height: 550)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: .black.opacity(0.2), radius: 20)
                    .padding(.horizontal, 30)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
                }
            }
            .task {
                viewModel.userId = authManager.currentUserId
                await viewModel.loadCollections()
            }
            .navigationDestination(isPresented: $navigateToStory) {
                StoryView()
            }
        }
    }
}

#Preview {
    CollectionListView()
        .environment(AuthManager(service: SupabaseAuthService()))
}
