//
//  LookReviewSheet.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/5/26.
//

import SwiftUI

struct LookReviewSheet: View {
    let look: Look
    let viewModel: FittingViewModel
    var onClose: () -> Void = {}

    private let predefinedAreas = FittingConstants.predefinedNoteAreas

    init(look: Look, viewModel: FittingViewModel, onClose: @escaping () -> Void = {}) {
        self.look = look
        self.viewModel = viewModel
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
        .task(id: look.id) {
            await viewModel.selectLook(look)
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
                media: viewModel.fittingSessionMedia,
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
                statusSection
                    .padding(.top, 4)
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
            Text("\(viewModel.activeLook?.name ?? look.name) · document each garment below")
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
                    onchangetapped: {}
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
                    note: Binding(
                        get: { noteText(for: area) },
                        set: { _ in }
                    ),
                    isReadOnly: true
                )
            }
        }
    }

    private var customNotesSection: some View {
        Group {
            if !viewModel.customNotes().isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    Divider()
                        .padding(.vertical, 4)

                    ForEach(viewModel.customNotes()) { note in
                        FitNoteCardView(
                            area: customNoteTitle(for: note),
                            note: .constant(note.note),
                            isReadOnly: true
                        )
                    }
                }
            }
        }
    }

    private func customNoteTitle(for note: FitNote) -> String {
        let title = FittingConstants.displayTitle(forPersistedArea: note.area)
        return title.isEmpty ? FittingConstants.defaultCustomNoteTitle : title
    }

    private var statusSection: some View {
        GarmentFittingStatusRow(
            garmentName: viewModel.activeGarment?.name ?? "",
            selectedStatus: viewModel.activeGarment?.fittingStatus ?? .pending,
            isInteractive: false
        )
    }

    private func noteText(for area: String) -> String {
        viewModel.predefinedNoteText(for: area, garmentId: viewModel.activeGarmentId)
    }
}
