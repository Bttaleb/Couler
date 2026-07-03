//
//  FittingRoomView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import PhotosUI
import SwiftUI

struct FittingRoomView: View {
    @Environment(AuthManager.self) private var authManager
    @State var viewModel: FittingViewModel
    let collectionName: String

    /// Hi-fi mirrors Design/Fabrics framing: fills the pipeline stage minus shared horizontal gutters.
    private let fittingStudioMinimumWidth: CGFloat = 680
    private let fittingLeftFraction: CGFloat = 0.45

    private let horizontalInset: CGFloat = 18
    private let cardPadding: CGFloat = 22
    private let columnGap: CGFloat = 14

    /// Collection label (e.g. name) kept subtle; pipeline header already shows season.
    private let showCollectionNameInBody: Bool = false

    var onNext: () -> Void = {}

    private let predefinedAreas = FittingConstants.predefinedNoteAreas

    @State private var showPhotoPicker = false
    @State private var pickedItem: [PhotosPickerItem] = []

    var body: some View {
        ZStack {
            Color.coulerCream
                .ignoresSafeArea(edges: [.horizontal, .bottom])

            GeometryReader { geo in
                if geo.size.width >= fittingStudioMinimumWidth {
                    iPadStudioLayout(size: geo.size)
                } else {
                    compactScrollLayout
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
        }
        .onAppear {
            viewModel.currentUserId = authManager.currentUserId
        }
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $pickedItem,
            maxSelectionCount: 10,
            matching: .any(of: [.images, .videos])
        )
        .onChange(of: pickedItem) { _, newItems in
            guard !newItems.isEmpty, let uid = authManager.currentUserId else {
                pickedItem = []
                return
            }
            Task {
                var images: [UIImage] = []
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        images.append(image)
                    }
                }
                pickedItem = []
                if !images.isEmpty {
                    await viewModel.uploadFittingPhotos(images, userId: uid)
                }
            }
        }
    }

    // MARK: - Hi-fi landscape (matches Design / Fabrics stage framing)

    private func iPadStudioLayout(size: CGSize) -> some View {
        let innerW = size.width - horizontalInset * 2 - columnGap
        let leftW = innerW * fittingLeftFraction
        let rightW = innerW - leftW

        return HStack(alignment: .top, spacing: columnGap) {
            fittingLeftStudioCard
                .frame(width: leftW)
                .frame(maxHeight: .infinity)

            fittingRightStudioCard
                .frame(width: rightW)
                .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, horizontalInset)
        .padding(.bottom, 16)
        .frame(width: size.width, height: size.height, alignment: .top)
    }

    /// Photo / look rail — hi-fi titles live in this column.
    private var fittingLeftStudioCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            fittingLeftChromeHeader

            //todo : change await 
            LookTabBar(
                looks: viewModel.looks,
                activeLookId: viewModel.activeLookId,
                onSelect: { look in
                    Task {
                        // call load looks
                        await viewModel.selectLook(look) }
                }
            )

            PhotoCarouselView(
                media: viewModel.media,
                surfaceBackground: Color.white,
                cornerRadius: 18,
                showDotsWhenEmpty: true,
                onAddTapped: { showPhotoPicker = true }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .layoutPriority(1)
        }
        .padding(cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        )
    }

    /// Garment notes + Next — sibling card on cream, like Design tools column.
    private var fittingRightStudioCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView(.vertical, showsIndicators: true) {
                garmentNotesInner
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(alignment: .center) {
                Spacer(minLength: 0)
                nextCapsuleButton
            }
            .padding(.top, 12)
        }
        .padding(cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        )
    }

    private var fittingLeftChromeHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Fitting Room")
                .font(.title.weight(.bold))
                .foregroundStyle(AuthFormColors.ink)
                .fontWidth(.expanded)

            Text("Add images and document how garments fit on the body, proportion is everything.")
                .font(.subheadline)
                .fontWeight(.light)
                .foregroundStyle(AuthFormColors.muted)
                .fixedSize(horizontal: false, vertical: true)

            if showCollectionNameInBody,
               !collectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(collectionName)
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted.opacity(0.9))
            }
        }
    }

    // MARK: - Compact layout

    private var compactScrollLayout: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 14) {
                fittingLeftChromeHeader
                    .padding(.horizontal, 4)

                VStack(alignment: .leading, spacing: 14) {
                    LookTabBar(
                        looks: viewModel.looks,
                        activeLookId: viewModel.activeLookId,
                        onSelect: { look in
                            Task { await viewModel.selectLook(look) }
                        }
                    )

                    PhotoCarouselView(
                        media: viewModel.media,
                        surfaceBackground: Color.white,
                        cornerRadius: 18,
                        showDotsWhenEmpty: true,
                        onAddTapped: { showPhotoPicker = true }
                    )
                    .frame(minHeight: 340)

                    Divider().opacity(0.35)

                    garmentNotesInner
                }
                .padding(cardPadding)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
                )

                HStack {
                    Spacer(minLength: 0)
                    nextCapsuleButton
                }
                .padding(.horizontal, horizontalInset - 8)
                .padding(.bottom, 8)
            }
            .padding(.horizontal, horizontalInset)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Garment notes (shared)

    private var garmentNotesInner: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Garment Notes")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AuthFormColors.ink)
                    .fontWidth(.expanded)

                Text("\(viewModel.activeLook?.name ?? "—") - document each garment below")
                    .font(.caption)
                    .fontWeight(.light)
                    .foregroundStyle(AuthFormColors.muted)
            }

            if let message = viewModel.error {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(Color.red.opacity(0.9))
                    .multilineTextAlignment(.leading)
            }

            GarmentsTabBar(
                garments: viewModel.garments,
                activeGarmentId: viewModel.activeGarmentId,
                onSelect: { garment in
                    Task { await viewModel.selectGarment(garment) }
                }
            )

            if let fabric = viewModel.activeGarment?.fabric.first {
                GarmentsFabricCard(
                    fabric: fabric,
                    onchangetapped: {
                        // Fabric change sheet later
                    }
                )
            } else {
                Text("No fabric linked yet")
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted)
                    .padding(.vertical, 6)
            }

            VStack(spacing: 14) {
                ForEach(predefinedAreas, id: \.self) { area in
                    FitNoteCardView(
                        area: area,
                        note: predefinedNoteBinding(area: area)
                    )
                }
            }

            Divider()
                .padding(.vertical, 4)

            Button(action: { viewModel.addCustomNote() }) {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                    Text("Add custom note")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(AuthFormColors.inputFill)
                )
            }
            .buttonStyle(.plain)

            VStack(spacing: 14) {
                ForEach(viewModel.customNotes()) { note in
                    CustomNoteCardView(
                        title: customTitleBinding(noteId: note.id),
                        note: customNoteBinding(noteId: note.id),
                        onDelete: {
                            Task { await viewModel.removeCustomNote(noteId: note.id) }
                        }
                    )
                }
            }

            statusSection
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusSection: some View {
        GarmentFittingStatusRow(
            garmentName: viewModel.activeGarment?.name ?? "",
            selectedStatus: viewModel.activeGarment?.fittingStatus ?? .pending,
            isInteractive: true
        ) { status in
            Task { await viewModel.setFittingStatus(status) }
        }
    }

    private var nextCapsuleButton: some View {
        Button(action: onNext) {
            Text("Next")
                .font(.system(size: 14, weight: .semibold))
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

    private func customTitleBinding(noteId: UUID) -> Binding<String> {
        Binding(
            get: {
                guard let note = viewModel.customNotes().first(where: { $0.id == noteId }) else { return "" }
                return FittingConstants.displayTitle(forPersistedArea: note.area)
            },
            set: { newTitle in
                viewModel.error = nil
                let body = viewModel.customNotes().first(where: { $0.id == noteId })?.note ?? ""
                viewModel.applyCustomNoteDraft(noteId: noteId, title: newTitle, note: body)
            }
        )
    }

    private func customNoteBinding(noteId: UUID) -> Binding<String> {
        Binding(
            get: {
                viewModel.customNotes().first(where: { $0.id == noteId })?.note ?? ""
            },
            set: { newText in
                viewModel.error = nil
                let title = viewModel.customNotes()
                    .first(where: { $0.id == noteId })
                    .map { FittingConstants.displayTitle(forPersistedArea: $0.area) } ?? ""
                viewModel.applyCustomNoteDraft(noteId: noteId, title: title, note: newText)
            }
        )
    }

    private func predefinedNoteBinding(area: String) -> Binding<String> {
        Binding(
            get: {
                viewModel.predefinedNoteText(for: area, garmentId: viewModel.activeGarmentId)
            },
            set: { newText in
                viewModel.error = nil
                viewModel.applyPredefinedNoteDraft(displayArea: area, note: newText)
            }
        )
    }
}

#Preview {
    let vm = FittingViewModel(collectionId: UUID())
    vm.isPreview = true

    vm.looks = (1...8).map {
        Look(collectionId: vm.collectionId, name: "Look 0\($0)")
    }
    vm.activeLookId = vm.looks.first?.id

    let lookId = vm.activeLookId ?? UUID()
    vm.garments = ["Blazer", "Shirt", "Trouser"].map {
        Garment(lookId: lookId, name: $0)
    }
    vm.activeGarmentId = vm.garments.first?.id

    return FittingRoomView(
        viewModel: vm,
        collectionName: "FW26 Collection"
    )
    .environment(AuthManager(service: SupabaseAuthService()))
}
