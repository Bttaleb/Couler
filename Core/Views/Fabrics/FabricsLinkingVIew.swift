//
//  FabricsLinkingVIew.swift
//  Atelier
//  Holds the state for both view models and modal-opening flag -> fabrics library enlarged
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftUI

struct FabricsLinkingView: View {
    @Environment(AuthManager.self) private var authManager
    let collectionId: UUID
    var collectionSeasonLabel: String = "FW26 Collection"

    @State private var fabricsViewModel = FabricsViewModel()
    @State private var looksVM: FabricLooksViewModel
    @State private var selectedLookId: UUID?

    @State private var fabricBank: [Fabric] = []
    @State private var isFullLibraryPresented = false

    init(collectionId: UUID, collectionSeasonLabel: String = "FW26 Collection") {
        self.collectionId = collectionId
        self.collectionSeasonLabel = collectionSeasonLabel
        _looksVM = State(initialValue: FabricLooksViewModel(collectionId: collectionId))
    }

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            FabricLooksListView(viewModel: looksVM, selectedLookId: $selectedLookId)
                .frame(maxWidth: 240)

            RoundedRectangle(cornerRadius: 18)
                .fill(Color.coulerCream)
                .overlay {
                    Text("sketch from Design stage")
                        .font(.caption)
                        .foregroundStyle(AuthFormColors.muted)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .frame(maxWidth: .infinity, minHeight: 320)

            VStack(alignment: .leading, spacing: 16) {
                FabricsLibraryCard(
                    bankFabrics: fabricBank,
                    onOpenLibrary: { isFullLibraryPresented = true }
                )
                garmentsPlaceholderCard
                Spacer(minLength: 0)
            }
            .frame(maxWidth: 340, alignment: .topLeading)
        }
        .padding(16)
        .task(id: authManager.currentUserId) {
            fabricsViewModel.userId = authManager.currentUserId
            await fabricsViewModel.loadFabric()
        }
        .onChange(of: authManager.currentUserId) { _, _ in
            fabricsViewModel.userId = authManager.currentUserId
            Task { await fabricsViewModel.loadFabric() }
        }
        .onChange(of: isFullLibraryPresented) { _, isOpen in
            guard isOpen else { return }
            fabricsViewModel.userId = authManager.currentUserId
            Task { await fabricsViewModel.loadFabric() }
        }
        .fullScreenCover(isPresented: $isFullLibraryPresented) {
            FabricsLibView(
                sharedFabricsViewModel: fabricsViewModel,
                collectionSeasonLabel: collectionSeasonLabel,
                onFabricBanked: { fabric in
                    if !fabricBank.contains(where: { $0.id == fabric.id }) {
                        fabricBank.append(fabric)
                    }
                }
            )
        }
    }

    private var garmentsPlaceholderCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Garments")
                .font(.title3.bold())
                .foregroundStyle(AuthFormColors.ink)
                .fontWidth(.expanded)
            Text("Drag your fabrics from your library above to the selected garments below")
                .font(.caption)
                .fontWeight(.light)
                .foregroundStyle(AuthFormColors.muted)
                .fixedSize(horizontal: false, vertical: true)

            Text("")
                .font(.caption)
                .foregroundStyle(AuthFormColors.muted.opacity(0.75))
                .frame(maxWidth: .infinity, minHeight: 120, alignment: .center)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(AuthFormColors.secondaryStroke.opacity(0.4), lineWidth: 1)
                )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}

#Preview {
    FabricsLinkingView(collectionId: UUID())
        .environment(AuthManager(service: SupabaseAuthService()))
}
