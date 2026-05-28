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
            .simultaneously(with: RotationGesture().onChanged { item.rotation = $0 })
            .simultaneously(with: MagnificationGesture().onChanged { item.scale = $0 })
    }
}

struct MoodboardView: View {
    @Binding var collection: Collection
    @Binding var currentStep: Int
    @State private var items: [MoodboardPhotos] = []
    @State private var selectedPickerItems: [PhotosPickerItem] = []

    /// Original mood-board proportions (reference artboard).
    private let canvasAspect: CGFloat = 830 / 700

    /// Two-column hi-fi layout at this width and above (iPad landscape / large window).
    private let wideStoryLayoutThreshold: CGFloat = 720

    var body: some View {
        ZStack {
            Color("coulerCream")
                .ignoresSafeArea(edges: [.horizontal, .bottom])

            GeometryReader { geo in
                if geo.size.width >= wideStoryLayoutThreshold {
                    wideStoryLayout(in: geo)
                } else {
                    compactStoryLayout(in: geo)
                }
            }
        }
        .onChange(of: selectedPickerItems) { _, newItems in
            Task {
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        let newPhoto = MoodboardPhotos(
                            image: Image(uiImage: uiImage),
                            position: CGPoint(x: 120, y: 140)
                        )
                        await MainActor.run { items.append(newPhoto) }
                    }
                }
            }
            selectedPickerItems = []
        }
    }

    // MARK: - Hi-fi iPad layout (no scroll, ~2:1 split, bottom “Next”)

    private func wideStoryLayout(in geo: GeometryProxy) -> some View {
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
                moodBoardCard(size: CGSize(width: wMood, height: cardH))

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

    private func compactStoryLayout(in geo: GeometryProxy) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                titleRow
                    .padding(.horizontal, 20)

                moodBoardCard(size: nil)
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
    private func moodBoardCard(size: CGSize?) -> some View {
        Group {
            if let size {
                moodBoardInterior
                    .frame(width: size.width, height: size.height)
            } else {
                moodBoardInterior
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var moodBoardInterior: some View {
        ZStack {
            GeometryReader { geo in
                let sz = geo.size
                ForEach($items) { $item in
                    MoodboardItem(canvasSize: sz, item: $item, collection: $collection) {
                        items.removeAll { $0.id == item.id }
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
}
