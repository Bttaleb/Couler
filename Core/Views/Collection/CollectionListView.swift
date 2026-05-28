import Foundation
import SwiftUI

struct CollectionListView: View {
    @State private var shouldPresentSheet = false
    @State private var isProfileOverlayPresented = false
    /// Programmatic pipeline push (replaces `NavigationPath` + `Collection`, which can fail to resolve destinations on some OS versions).
    @State private var pipelineCollection: Collection?
    @State private var viewModel = CollectionsViewModel()
    
    @Environment(AuthManager.self) private var authManager
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    
    private var horizontalContentPadding: CGFloat {
        horizontalSizeClass == .compact ? 20 : 36
    }
    
    private var collectionGridColumns: [GridItem] {
        switch horizontalSizeClass {
        case .compact:
            return [GridItem(.flexible(), spacing: 16)]
        default:
            return [
                GridItem(.flexible(), spacing: 20),
                GridItem(.flexible(), spacing: 20),
            ]
        }
    }
    
    var starredText = "Your most important\ncollections, always within reach"
    var collectionsText = "All your collections in one place.\nTap \"+\" to begin a new collection"
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("coulerCream")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    SearchHeaderView(
                        searchText: $viewModel.searchText,
                        isProfilePresented: $isProfileOverlayPresented
                    )
                    
                    Spacer(minLength: 80)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 44) {
                            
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
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, horizontalContentPadding)
                            .padding(.top, 8)
                            
                            Spacer(minLength: 120)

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
                                    LazyVGrid(columns: collectionGridColumns, spacing: 20) {
                                        ForEach(viewModel.filteredCollections, id: \.id) { collection in
                                            Button {
                                                pipelineCollection = collection
                                            } label: {
                                                CollectionCardView(collection: collection)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, horizontalContentPadding)
                            .padding(.bottom, 32)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .scrollIndicators(.visible)
                }
                .blur(radius: shouldPresentSheet || isProfileOverlayPresented ? 5 : 0)
                
                // --- RESPONSIVE OVERLAY ---
                if shouldPresentSheet {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture { shouldPresentSheet = false }

                    GeometryReader { geo in
                        let gutter = horizontalContentPadding + 24
                        let cardWidth = min(geo.size.width - gutter * 2, 720)
                        ZStack {
                            NewCollectionView(
                                isPresented: $shouldPresentSheet,
                                onBegin: { name, season, designer, color in
                                    Task {
                                        guard let userId = authManager.currentUserId else { return }
                                        let narrative = designer.isEmpty ? nil : designer
                                        let seasonOpt = season.isEmpty ? nil : season
                                        let color = color.isEmpty ? nil : color
                                        if let created = await viewModel.createCollection(
                                            name: name,
                                            season: seasonOpt,
                                            designerName: designer,
                                            coverColorHex: color,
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
                            .frame(width: cardWidth)
                            .frame(maxHeight: geo.size.height - 40)
                            .fixedSize(horizontal: false, vertical: true)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .shadow(color: .black.opacity(0.18), radius: 24, x: 0, y: 12)
                        }
                        .frame(width: geo.size.width, height: geo.size.height)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .zIndex(1)
                }

                if isProfileOverlayPresented {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.spring(response: 0.38, dampingFraction: 0.92)) {
                                isProfileOverlayPresented = false
                            }
                        }

                    GeometryReader { geo in
                        let maxCard = horizontalSizeClass == .regular ? 480.0 : 420.0
                        let sideGutter = horizontalContentPadding + 8
                        ZStack {
                            ProfileOverlayView(isPresented: $isProfileOverlayPresented)
                                .frame(maxWidth: min(geo.size.width - sideGutter * 2, maxCard))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(width: geo.size.width, height: geo.size.height)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .zIndex(2)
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

#Preview {
    CollectionListView()
        .environment(AuthManager(service: SupabaseAuthService()))
}
