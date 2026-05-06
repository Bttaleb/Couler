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

    /// Same pattern as ``DesignView`` — advance the pipeline stage.
    @Binding var currentStep: Int

    @State private var fabricsViewModel = FabricsViewModel()
    @State private var looksVM: FabricLooksViewModel
    @State private var selectedLookId: UUID?

    @State private var fabricBank: [Fabric] = []
    @State private var isFullLibraryPresented = false

    /// Hi-fi: narrow rail · wide look preview · library + garments.
    private let leftColumnFraction: CGFloat = 0.20
    private let centerColumnFraction: CGFloat = 0.45

    private let horizontalInset: CGFloat = 18
    private let columnGap: CGFloat = 14

    /// Below this width, use a stacked scroll layout (phone / narrow window).
    private let threeColumnMinimumWidth: CGFloat = 680

    init(collectionId: UUID, collectionSeasonLabel: String = "FW26 Collection", currentStep: Binding<Int>) {
        self.collectionId = collectionId
        self.collectionSeasonLabel = collectionSeasonLabel
        self._currentStep = currentStep
        _looksVM = State(initialValue: FabricLooksViewModel(collectionId: collectionId))
    }

    var body: some View {
        GeometryReader { geo in
            if geo.size.width >= threeColumnMinimumWidth {
                iPadFabricsLayout(size: geo.size)
            } else {
                compactFabricsScroll
                    .frame(width: geo.size.width, height: geo.size.height)
            }
        }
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
        .onChange(of: currentStep) { _, stage in
            guard stage == 2 else { return }
            Task { await looksVM.load() }
        }
    }

    // MARK: - Hi-fi landscape (iPad)

    private func iPadFabricsLayout(size: CGSize) -> some View {
        let innerW = size.width - horizontalInset * 2 - columnGap * 2
        let leftW = innerW * leftColumnFraction
        let centerW = innerW * centerColumnFraction
        let rightW = innerW * (1 - leftColumnFraction - centerColumnFraction)

        return HStack(alignment: .top, spacing: columnGap) {
            FabricLooksListView(viewModel: looksVM, selectedLookId: $selectedLookId)
                .frame(width: leftW)
                .frame(maxHeight: .infinity)

            fabricsCenterColumn
                .frame(width: centerW)
                .frame(maxHeight: .infinity)

            fabricsRightToolsColumn
                .frame(width: rightW)
                .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, horizontalInset)
        .padding(.bottom, 16)
        .frame(width: size.width, height: size.height, alignment: .top)
    }

    private var fabricsCenterColumn: some View {
        let row = looksVM.rows.first { $0.id == selectedLookId }

        return VStack(alignment: .leading, spacing: 12) {
            Group {
                if let row {
                    Text(row.look.name)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AuthFormColors.ink)
                        .fontWidth(.expanded)
                    Text("Assign materials to each garment")
                        .font(.subheadline)
                        .fontWeight(.light)
                        .foregroundStyle(AuthFormColors.muted)
                } else if looksVM.isLoading {
                    Text("Looks")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AuthFormColors.ink.opacity(0.35))
                } else {
                    Text("No look selected")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AuthFormColors.ink)
                    Text("Select a look on the left to link fabrics.")
                        .font(.subheadline)
                        .fontWeight(.light)
                        .foregroundStyle(AuthFormColors.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            fabricsLookPreviewShell
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var fabricsLookPreviewShell: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)

            GeometryReader { geo in
                let pad: CGFloat = 18
                let inner = CGSize(
                    width: max(geo.size.width - pad * 2, 40),
                    height: max(geo.size.height - pad * 2, 40)
                )

                FabricsSketchPreviewCard(sketchURLString: selectedFabricLookRow?.thumbnailURL)
                    .frame(width: inner.width, height: inner.height)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(pad)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var selectedFabricLookRow: FabricLookRow? {
        guard let sid = selectedLookId else { return nil }
        return looksVM.rows.first { $0.id == sid }
    }

    private var fabricsRightToolsColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            FabricsLibraryCard(
                bankFabrics: fabricBank,
                onOpenLibrary: { isFullLibraryPresented = true }
            )
            .frame(maxWidth: .infinity)

            garmentsPlaceholderCard
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(alignment: .center) {
                Spacer(minLength: 0)
                continueToFittingButton
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var compactFabricsScroll: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: 18) {
                FabricLooksListView(viewModel: looksVM, selectedLookId: $selectedLookId)

                fabricsCenterColumn
                    .frame(minHeight: 280)

                VStack(alignment: .leading, spacing: 16) {
                    FabricsLibraryCard(
                        bankFabrics: fabricBank,
                        onOpenLibrary: { isFullLibraryPresented = true }
                    )
                    garmentsPlaceholderCard
                        .frame(minHeight: 200)

                    HStack {
                        Spacer(minLength: 0)
                        continueToFittingButton
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 24)
        }
    }

    private var continueToFittingButton: some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.88)) {
                currentStep = 3
            }
        } label: {
            HStack(spacing: 10) {
                Text("Continue to Fitting")
                    .font(.system(size: 14, weight: .semibold))
                Image(systemName: "arrow.right")
                    .font(.system(size: 13, weight: .semibold))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 11)
            .background(Color.black)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: true)
    }

    private var garmentsPlaceholderCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Garments")
                .font(.title3.bold())
                .foregroundStyle(AuthFormColors.ink)
                .fontWidth(.expanded)
            Text("Drag your fabrics from your library above to the selected garments below")
                .font(.caption)
                .fontWeight(.light)
                .foregroundStyle(AuthFormColors.muted)
                .fixedSize(horizontal: false, vertical: true)

            Text("Garment slots will appear here for the selected look.")
                .font(.caption)
                .foregroundStyle(AuthFormColors.muted.opacity(0.75))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 140, alignment: .center)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(AuthFormColors.secondaryStroke.opacity(0.35), lineWidth: 1)
                )
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
    }
}

#Preview {
    @Previewable @State var step = 2
    FabricsLinkingView(collectionId: UUID(), currentStep: $step)
        .environment(AuthManager(service: SupabaseAuthService()))
}

// MARK: - Sketch preview (reads same `media` sketch rows as Design uploads)

private struct FabricsSketchPreviewCard: View {
    let sketchURLString: String?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.coulerCream)

            if let sketchURLString,
               let url = URL(string: sketchURLString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(10)
                    case .failure:
                        emptyState
                    @unknown default:
                        emptyState
                    }
                }
            } else {
                emptyState
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.title2)
                .foregroundStyle(AuthFormColors.muted.opacity(0.45))
            Text("No sketch for this look yet")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(AuthFormColors.muted)
                .multilineTextAlignment(.center)
            Text("Import a sketch in Design while this look is selected.")
                .font(.caption2)
                .fontWeight(.light)
                .foregroundStyle(AuthFormColors.muted.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
        }
        .padding()
    }
}
