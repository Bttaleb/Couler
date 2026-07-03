//
//  FinalApprovalView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//


import SwiftUI

struct FinalApprovalView: View {
    @State var viewModel: FittingViewModel
    let collectionName: String
    var onBack: () -> Void = {}

    @State private var selectedLook: Look?
    @State private var savedTipkits: [SavedTipkitExport] = []
    @State private var reshareURL: URL?
    @State private var showReshareSheet = false

    var body: some View {
        ZStack {
            AuthFormColors.page
                .ignoresSafeArea(edges: [.horizontal, .bottom])

            VStack(spacing: 16) {
                Spacer().frame(height: 12)
                // reserved for FittingProgressStepper

                header

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        ApprovalStatRow(
                            total: totalLooks,
                            approved: approvedCount,
                            needsWork: needsWorkCount,
                            pending: pendingCount
                        )

                        looksGrid

                        SharedTipkitsSection(
                            collectionId: viewModel.collectionId,
                            exports: savedTipkits
                        ) { url in
                            reshareURL = url
                            showReshareSheet = true
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                bottomBar
            }
        }
        .onAppear { reloadSavedTipkits() }
        .fullScreenCover(item: $selectedLook) { look in
            LookReviewSheet(
                look: look,
                collectionName: collectionName,
                viewModel: viewModel,
                onClose: { selectedLook = nil },
                onTipkitSaved: { reloadSavedTipkits() }
            )
        }
        .sheet(isPresented: $showReshareSheet, onDismiss: { reshareURL = nil }) {
            if let reshareURL {
                ActivityShareSheet(items: [reshareURL]) {
                    showReshareSheet = false
                }
            }
        }
    }

    private func reloadSavedTipkits() {
        savedTipkits = TipkitExportStore.shared.list(collectionId: viewModel.collectionId)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Final Approval")
                    .font(.system(size: 36, weight: .bold))
                    .fontWidth(.expanded)
                    .foregroundStyle(AuthFormColors.ink)

                Text("Review all looks before the collection goes to production")
                    .font(.subheadline)
                    .foregroundStyle(AuthFormColors.muted)
            }
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private let lookCardSpacing: CGFloat = 16
    private let lookCardMinWidth: CGFloat = 200
    private let lookCardMaxWidth: CGFloat = 240

    private var looksGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(
                    .adaptive(minimum: lookCardMinWidth, maximum: lookCardMaxWidth),
                    spacing: lookCardSpacing
                ),
            ],
            alignment: .leading,
            spacing: lookCardSpacing
        ) {
            ForEach(viewModel.looks) { look in
                LookReviewCard(
                    lookName: look.name,
                    thumbnailURL: viewModel.lookThumbnailURLByLookId[look.id],
                    garmentCount: look.garment.count,
                    linkedFabricCount: linkedFabricCount(in: look),
                    status: statusFor(look: look),
                    onTap: { selectedLook = look }
                )
            }
        }
    }

    private var bottomBar: some View {
        HStack {
            Button(action: onBack) {
                Text("Back to collections")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(AuthFormColors.ink))
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
    }

    private var totalLooks: Int { viewModel.looks.count }

    private var approvedCount: Int {
        viewModel.looks.filter { allApproved(in: $0) }.count
    }

    private var needsWorkCount: Int {
        viewModel.looks.filter { anyNeedsWork(in: $0) }.count
    }

    private var pendingCount: Int {
        totalLooks - approvedCount - needsWorkCount
    }

    
    // MARK: - Per-look helpers

    /// True when the look has at least one garment AND every garment is .approved.
    private func allApproved(in look: Look) -> Bool {
        !look.garment.isEmpty && look.garment.allSatisfy { $0.fittingStatus == .approved }
    }

    /// True when ANY garment on the look is .needsWork.
    private func anyNeedsWork(in look: Look) -> Bool {
        look.garment.contains { $0.fittingStatus == .needsWork }
    }

    /// Look-level status: anyNeedsWork → .needsWork; else allApproved → .approved; else .pending.
    private func statusFor(look: Look) -> Garment.FittingStatus {
        if anyNeedsWork(in: look) { return .needsWork }
        if allApproved(in: look) { return .approved }
        return .pending
    }

    /// Count of garments on this look that have at least one fabric linked.
    private func linkedFabricCount(in look: Look) -> Int {
        look.garment.filter { !$0.fabric.isEmpty }.count
    }
}


#Preview {
    let vm = FittingViewModel(collectionId: UUID())
    vm.isPreview = true

    vm.looks = (1...2).map { i in
        Look(collectionId: vm.collectionId, name: "Look 0\(i)")
    }

    return FinalApprovalView(
        viewModel: vm,
        collectionName: "",
        onBack: { print("back") }
    )
}
