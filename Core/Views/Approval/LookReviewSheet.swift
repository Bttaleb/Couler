//
//  LookReviewSheet.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/5/26.
//

import SwiftUI

struct LookReviewSheet: View {
    let look: Look
    @State private var viewModel: FittingViewModel
    var onClose: () -> Void = {}

    private let predefinedAreas = ["Fit issue:", "Proportion:", "Fabric Behavior:"]

    init(look: Look, onClose: @escaping () -> Void = {}) {
        self.look = look
        self._viewModel = State(initialValue: FittingViewModel(collectionId: look.collectionId))
        self.onClose = onClose
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            AuthFormColors.page.ignoresSafeArea()

            HStack(alignment: .top, spacing: 16) {
                photoColumn
                rightPanel
            }
            .padding(24)
            .padding(.top, 32)

            closeButton
                .padding(20)
        }
        .task {
            viewModel.activeLookId = look.id
            await viewModel.load()
        }
    }

    
    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)
                .frame(width: 36, height: 36)
                .background(Circle().fill(AuthFormColors.inputFill))
        }
        .buttonStyle(.plain)
    }


    private var photoColumn: some View {
        VStack(spacing: 8) {
            PhotoCarouselView(
                media: viewModel.media,
                onAddTapped: {
                    // Approval is read-only — no add action
                }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack {
                Text(look.name)
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted)
                Spacer()
                // page dots already render inside PhotoCarouselView
            }
            .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var rightPanel: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                garmentTabs
                linkedFabricSection
                predefinedNotesSection
                customNotesSection
                statusAndActions
            }
            .padding(24)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white)
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Garment Notes")
                .font(.system(size: 28, weight: .bold))
                .fontWidth(.expanded)
                .foregroundStyle(AuthFormColors.ink)
            Text("\(viewModel.activeLook?.name ?? "—") · document each garment below")
                .font(.caption)
                .foregroundStyle(AuthFormColors.muted)
        }
    }

    private var garmentTabs: some View {
        GarmentsTabBar(
            garments: viewModel.garments,
            activeGarmentId: viewModel.activeGarmentId,
            onSelect: { garment in
                Task { await viewModel.selectGarment(garment) }
            }
        )
    }

    private var linkedFabricSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("LINKED FABRICS")
                .font(.caption2)
                .tracking(1.2)
                .foregroundStyle(AuthFormColors.muted)

            if let fabric = viewModel.activeGarment?.fabric.first {
                GarmentsFabricCard(
                    fabric: fabric,
                    onchangetapped: {
                        // read-only in approval — no fabric change
                    }
                )
            } else {
                Text("No fabric linked")
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted)
                    .padding(.vertical, 12)
            }
        }
    }

    private var predefinedNotesSection: some View {
        VStack(spacing: 14) {
            ForEach(predefinedAreas, id: \.self) { area in
                FitNoteCardView(
                    area: area,
                    note: .constant(noteText(for: area))
                )
                .allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder
    private var customNotesSection: some View {
        if !customNotes.isEmpty {
            Divider().padding(.vertical, 4)

            VStack(spacing: 14) {
                ForEach(customNotes) { note in
                    CustomNoteCardView(
                        area: .constant(note.area),
                        note: .constant(note.note)
                    )
                    .allowsHitTesting(false)
                }
            }
        }
    }

    
    private var statusAndActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overall Status — \(viewModel.activeGarment?.name ?? "")")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)

            ApprovalActionButtons(
                onMarkApproved: {
                    Task { await viewModel.setFittingStatus(.approved) }
                },
                onMarkNeedsWork: {
                    Task { await viewModel.setFittingStatus(.needsWork) }
                },
                onShare: {
                    // TODO: PDF export to manufacturer (deferred)
                }
            )
        }
        .padding(.top, 4)
    }

    
    private func noteText(for area: String) -> String {
        viewModel.fitNotes.first(where: {
            $0.area == area && $0.garmentId == viewModel.activeGarmentId
        })?.note ?? ""
    }

    private var customNotes: [FitNote] {
        viewModel.fitNotes.filter { note in
            note.garmentId == viewModel.activeGarmentId
                && !predefinedAreas.contains(note.area)
        }
    }
}
