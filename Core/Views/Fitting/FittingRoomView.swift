//
//  FittingRoomView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import PhotosUI
import SwiftUI

struct FittingRoomView: View {
    @State var viewModel: FittingViewModel
    @State private var localPhotos: [UIImage] = []
    let collectionName: String

    @State private var customNotesByContext: [String: [CustomNoteDraft]] = [:]
    @State private var lastContextKey: String?

    private var contextKey: String {
        let lookId = viewModel.activeLookId?.uuidString ?? "no-look"
        let garmentId = viewModel.activeGarmentId?.uuidString ?? "no-garment"
        return "\(lookId)|\(garmentId)"
    }

    /// Hi-fi mirrors Design/Fabrics framing: fills the pipeline stage minus shared horizontal gutters.
    private let fittingStudioMinimumWidth: CGFloat = 680
    private let fittingLeftFraction: CGFloat = 0.45

    private let horizontalInset: CGFloat = 18
    private let cardPadding: CGFloat = 22
    private let columnGap: CGFloat = 14

    /// Collection label (e.g. name) kept subtle; pipeline header already shows season.
    private let showCollectionNameInBody: Bool = false

    var onNext: () -> Void = {}

    private let predefinedAreas = ["Fit issue:", "Proportion:", "Fabric Behavior:"]

    @State private var showPhotoPicker = false
    @State private var pickedItem: [PhotosPickerItem] = []

    private struct CustomNoteDraft: Identifiable {
        let id = UUID()
        var area: String = ""
        var note: String = ""
    }

    @State private var customNotes: [CustomNoteDraft] = [CustomNoteDraft()]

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
        .task {
            await viewModel.load()
        }
        .onAppear {
            lastContextKey = contextKey
        }
        .onChange(of: contextKey) { _, newKey in
            swapContext(from: lastContextKey, to: newKey)
            lastContextKey = newKey
        }
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $pickedItem,
            maxSelectionCount: 10,
            matching: .any(of: [.images, .videos])
        )
        .onChange(of: pickedItem) { _, newItems in
            Task {
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        localPhotos.append(image)
                    }
                }
                pickedItem = []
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
                localImages: localPhotos,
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
                        localImages: localPhotos,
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

            VStack(spacing: 14) {
                ForEach($customNotes) { $draft in
                    CustomNoteCardView(
                        area: $draft.area,
                        note: $draft.note
                    )
                }
            }
            .onChange(of: customNotes.last?.area ?? "") { _, newValue in
                if !newValue.isEmpty {
                    customNotes.append(CustomNoteDraft())
                }
            }

            statusSection
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overall Status - \(viewModel.activeGarment?.name ?? "")")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)

            HStack(spacing: 10) {
                ForEach(Garment.FittingStatus.allCases, id: \.self) { status in
                    let isSelected = viewModel.activeGarment?.fittingStatus == status
                    Button {
                        Task { await viewModel.setFittingStatus(status) }
                    } label: {
                        FitStatusBadgeView(status: status)
                            .overlay {
                                Capsule()
                                    .stroke(AuthFormColors.ink, lineWidth: isSelected ? 2 : 0)
                                    .scaleEffect(isSelected ? 1.06 : 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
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

    private func swapContext(from oldKey: String?, to newKey: String) {
        if let oldKey = oldKey {
            customNotesByContext[oldKey] = customNotes
        }
        customNotes = customNotesByContext[newKey] ?? [CustomNoteDraft()]
    }

    private func predefinedNoteBinding(area: String) -> Binding<String> {
        Binding(
            get: {
                viewModel.fitNotes.first(where: {
                    $0.area == area && $0.garmentId == viewModel.activeGarmentId
                })?.note ?? ""
            },
            set: { newText in
                if var existing = viewModel.fitNotes.first(where: {
                    $0.area == area && $0.garmentId == viewModel.activeGarmentId
                }) {
                    existing.note = newText
                    existing.updatedAt = Date()
                    Task { await viewModel.updateNote(existing) }
                } else {
                    Task { await viewModel.addNote(area: area, note: newText) }
                }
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
}
