//
//  MoodBoardView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI
import PhotosUI

struct MoodboardItem: View {
    let canvasSize: CGSize
    @Binding var item: MoodboardPhotos
    @Binding var collection: Collection
    let onDelete: () -> Void
    var onLayoutChanged: () -> Void = {}

    private var dragMargin: CGFloat { max(12, min(24, canvasSize.width * 0.04)) }
    private var minX: CGFloat { dragMargin + 32 }
    private var maxX: CGFloat { max(minX + 20, canvasSize.width - dragMargin - 32) }
    private var minY: CGFloat { dragMargin + 40 }
    private var maxY: CGFloat { max(minY + 20, canvasSize.height - dragMargin - 40) }

    var body: some View {
        item.image
            .resizable()
            .scaledToFit()
            .frame(width: min(200, max(80, canvasSize.width * 0.22)))
            .scaleEffect(item.scale)
            .rotationEffect(item.rotation)
            .position(item.position)
            .contextMenu {
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Delete Photo", systemImage: "trash")
                }
            }
            .gesture(combinedGestures)
    }

    private var combinedGestures: some Gesture {
        DragGesture()
            .onChanged { value in
                let gridSpacing: CGFloat = 20
                let snappedX = round(value.location.x / gridSpacing) * gridSpacing
                let snappedY = round(value.location.y / gridSpacing) * gridSpacing
                item.position = CGPoint(
                    x: max(minX, min(snappedX, maxX)),
                    y: max(minY, min(snappedY, maxY))
                )
            }
            .onEnded { _ in onLayoutChanged() }
            .simultaneously(with: RotationGesture()
                .onChanged { item.rotation = $0 }
                .onEnded { _ in onLayoutChanged() })
            .simultaneously(with: MagnificationGesture()
                .onChanged { item.scale = $0 }
                .onEnded { _ in onLayoutChanged() })
    }
}

struct MoodboardView: View {
    @Environment(AuthManager.self) private var authManager
    @Binding var collection: Collection
    @Binding var currentStep: Int
    @State private var viewModel = StoryViewModel()
    @State private var selectedPickerItems: [PhotosPickerItem] = []
    @State private var layoutSaveTask: Task<Void, Never>?

    /// Original mood-board proportions (reference artboard).
    private let canvasAspect: CGFloat = 830 / 700

    /// Two-column hi-fi layout at this width and above (iPad landscape / large window).
    private let wideStoryLayoutThreshold: CGFloat = 720

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            Color("coulerCream")
                .ignoresSafeArea(edges: [.horizontal, .bottom])

            GeometryReader { geo in
                if geo.size.width >= wideStoryLayoutThreshold {
                    wideStoryLayout(in: geo, viewModel: viewModel)
                } else {
                    compactStoryLayout(in: geo, viewModel: viewModel)
                }
            }
        }
        .task(id: collection.id) {
            await viewModel.load(collectionId: collection.id)
        }
        .onChange(of: selectedPickerItems) { _, newItems in
            guard !newItems.isEmpty else { return }
            Task {
                guard let userId = authManager.currentUserId else {
                    await MainActor.run {
                        viewModel.error = "Sign in to save mood board photos."
                    }
                    await MainActor.run { selectedPickerItems = [] }
                    return
                }
                for pickerItem in newItems {
                    guard let data = try? await pickerItem.loadTransferable(type: Data.self),
                          let uiImage = UIImage(data: data)
                    else { continue }

                    let nextIndex = await MainActor.run { viewModel.items.count }
                    let position = CGPoint(
                        x: 120 + CGFloat(nextIndex) * 28,
                        y: 140 + CGFloat(nextIndex) * 22
                    )
                    await viewModel.upload(
                        image: uiImage,
                        collectionId: collection.id,
                        userId: userId,
                        position: position
                    )
                }
                await MainActor.run { selectedPickerItems = [] }
            }
        }
        .alert("Mood board", isPresented: Binding(
            get: { viewModel.error != nil },
            set: { if !$0 { viewModel.error = nil } }
        )) {
            Button("OK", role: .cancel) {
                viewModel.error = nil
            }
        } message: {
            Text(viewModel.error ?? "")
        }
    }

    private func scheduleLayoutSave(for item: MoodboardPhotos) {
        guard item.storagePath != nil else { return }
        layoutSaveTask?.cancel()
        layoutSaveTask = Task {
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            guard let current = viewModel.items.first(where: { $0.id == item.id }) else { return }
            await viewModel.persistLayout(for: current, collectionId: collection.id)
        }
    }

    // MARK: - Hi-fi iPad layout (no scroll, ~2:1 split, bottom “Next”)

    private func wideStoryLayout(in geo: GeometryProxy, viewModel: StoryViewModel) -> some View {
        let horizontalInset: CGFloat = 28
        let columnGap: CGFloat = 18
        let topChrome: CGFloat = 12
        let bottomChrome: CGFloat = 18
        let narrativeBottomChrome: CGFloat = 44 /// space for compact “Next” pill under narrative

        let innerW = max(geo.size.width - horizontalInset * 2 - columnGap, 200)
        let wMood = innerW * (2.0 / 3.0)
        let wNarr = innerW * (1.0 / 3.0)

        let headerReserve: CGFloat = 92
        let maxCardH = max(
            geo.size.height - topChrome - 14 - headerReserve - bottomChrome - narrativeBottomChrome,
            200
        )
        let idealFromWidth = wMood / canvasAspect
        let cardH = min(idealFromWidth, maxCardH)

        return VStack(alignment: .leading, spacing: 0) {
            titleRow
                .padding(.horizontal, horizontalInset)
                .padding(.top, topChrome)
                .padding(.bottom, 14)

            HStack(alignment: .top, spacing: columnGap) {
                moodBoardCard(size: CGSize(width: wMood, height: cardH), viewModel: viewModel)

                VStack(alignment: .leading, spacing: 10) {
                    NarrativeView(collection: $collection)
                        .frame(width: wNarr, height: cardH)

                    HStack {
                        Spacer(minLength: 0)
                        nextButton
                    }
                    .frame(maxWidth: wNarr, alignment: .trailing)
                }
                .frame(width: wNarr, alignment: .topLeading)
            }
            .padding(.horizontal, horizontalInset)

            Spacer(minLength: 0)
        }
        .padding(.bottom, bottomChrome)
        .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
    }

    // MARK: - Compact (smaller / portrait) — scroll if needed

    private func compactStoryLayout(in geo: GeometryProxy, viewModel: StoryViewModel) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                titleRow
                    .padding(.horizontal, 20)

                moodBoardCard(size: nil, viewModel: viewModel)
                    .aspectRatio(canvasAspect, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)

                VStack(alignment: .leading, spacing: 12) {
                    NarrativeView(collection: $collection)
                        .frame(minHeight: 240, maxHeight: 380)

                    HStack {
                        Spacer(minLength: 0)
                        nextButton
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 8)
            }
            .padding(.vertical, 10)
        }
        .frame(width: geo.size.width, height: geo.size.height)
    }

    private var titleRow: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Tell Your Story")
                    .font(.system(size: 28, weight: .bold, design: .default).width(.expanded))
                Text("Curate the visual language of your collection")
                    .foregroundStyle(Color.gray.opacity(0.92))
                    .font(.system(size: 15, design: .default).width(.expanded))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            PhotosPicker(selection: $selectedPickerItems, matching: .images) {
                ZStack {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 38, height: 38)
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var nextButton: some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.88)) {
                currentStep = 1
            }
        } label: {
            Text("Next")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 40)
                .padding(.vertical, 11)
                .background(Color.black)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: true)
    }

    /// When `size` is `nil`, size comes from aspect-ratio layout (compact path).
    private func moodBoardCard(size: CGSize?, viewModel: StoryViewModel) -> some View {
        Group {
            if let size {
                MoodBoardCanvas(viewModel: viewModel, collection: $collection, onLayoutChanged: scheduleLayoutSave)
                    .frame(width: size.width, height: size.height)
            } else {
                MoodBoardCanvas(viewModel: viewModel, collection: $collection, onLayoutChanged: scheduleLayoutSave)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct MoodBoardCanvas: View {
    @Bindable var viewModel: StoryViewModel
    @Binding var collection: Collection
    var onLayoutChanged: (MoodboardPhotos) -> Void

    var body: some View {
        ZStack {
            GeometryReader { geo in
                let sz = geo.size
                ForEach($viewModel.items) { $item in
                    MoodboardItem(canvasSize: sz, item: $item, collection: $collection) {
                        Task {
                            await viewModel.delete(item: item, collectionId: collection.id)
                        }
                    } onLayoutChanged: {
                        onLayoutChanged(item)
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var currentStep = 0
    @Previewable @State var collection = Collection(
        id: UUID(),
        teamId: nil,
        userId: UUID(),
        name: "Preview Collection",
        season: "FW26",
        narrative: nil
    )
    MoodboardView(collection: $collection, currentStep: $currentStep)
        .environment(AuthManager(service: SupabaseAuthService()))
}
