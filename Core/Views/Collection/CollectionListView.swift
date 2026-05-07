import Foundation
import SwiftUI

struct CollectionListView: View {
    @State private var shouldPresentSheet = false
    /// Programmatic pipeline push (replaces `NavigationPath` + `Collection`, which can fail to resolve destinations on some OS versions).
    @State private var pipelineCollection: Collection?
    @State private var viewModel = CollectionsViewModel()
    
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
                    SearchHeaderView(searchText: $viewModel.searchText)
                    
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
                                        ForEach(viewModel.filteredCollections, id: \.id) { collection in
                                            Button {
                                                pipelineCollection = collection
                                            } label : {
                                                CollectionCardView(collection: collection)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal, horizontalSizeClass == .compact ? 30 : 60)
                                }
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
                            onBegin: { name, season, designer in
                                Task {
                                    guard let userId = authManager.currentUserId else { return }
                                    let narrative = designer.isEmpty ? nil : designer
                                    let seasonOpt = season.isEmpty ? nil : season
                                    if let created = await viewModel.createCollection(
                                        name: name,
                                        season: seasonOpt,
                                        narrative: narrative,
                                        userId: userId
                                    ) {
                                        await MainActor.run {
                                            shouldPresentSheet = false
                                            pipelineCollection = created
                                        }
                                    }
                                }
                            }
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
                .navigationDestination(item: $pipelineCollection) { collection in
                    CollectionFlowView(collection: collection)
                }
            }
        }
    }
}


#Preview {
    CollectionListView()
        .environment(AuthManager(service: SupabaseAuthService()))
}
