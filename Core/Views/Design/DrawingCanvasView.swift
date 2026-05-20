//
//  DrawingCanvaView.swift
//  Atelier
//
//  Created by Emily Her on 4/24/26.
//

import PhotosUI
import SwiftUI
import UIKit

struct SketchItem: View {
    let canvasSize: CGSize
    @Binding var sketches: UserSketches
    let onDelete: () -> Void

    private var margin: CGFloat { max(14, canvasSize.width * 0.04) }
    private var minX: CGFloat { margin + 40 }
    private var maxX: CGFloat { max(minX + 24, canvasSize.width - margin - 40) }
    private var minY: CGFloat { margin + 45 }
    private var maxY: CGFloat { max(minY + 24, canvasSize.height - margin - 45) }

    var body: some View {
        sketches.image
            .resizable()
            .scaledToFit()
            .frame(width: min(200, max(72, canvasSize.width * 0.22)))
            .scaleEffect(sketches.scale)
            .rotationEffect(sketches.rotation)
            .position(sketches.position)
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
                sketches.position = CGPoint(
                    x: max(minX, min(snappedX, maxX)),
                    y: max(minY, min(snappedY, maxY))
                )
            }
            .simultaneously(with: RotationGesture().onChanged { sketches.rotation = $0 })
            .simultaneously(with: MagnificationGesture().onChanged { sketches.scale = $0 })
    }
}

struct DrawingCanvasView: View {
    /// When `true`, fills the Design center column edge-to-edge (landscape hi-fi).
    /// When `false`, keeps the original card aspect ratio for compact layouts / previews.
    var expandsToFillContainer: Bool = false

    /// Persisted uploads use this collection id (with ``activeLookId`` and auth).
    var collectionId: UUID?

    /// Sketches imported on the canvas are saved as `.sketch` media for this look (Fabrics reads the same URLs).
    @Binding var activeLookId: UUID?

    @Environment(AuthManager.self) private var authManager

    @State private var sketches: [UserSketches] = []
    @State private var selectedPickerSketches: [PhotosPickerItem] = []

    private let outerAspect: CGFloat = 650 / 750

    init(
        expandsToFillContainer: Bool = false,
        collectionId: UUID? = nil,
        activeLookId: Binding<UUID?> = .constant(nil)
    ) {
        self.expandsToFillContainer = expandsToFillContainer
        self.collectionId = collectionId
        self._activeLookId = activeLookId
    }

    var body: some View {
        Group {
            if expandsToFillContainer {
                flexibleCanvasBody
            } else {
                aspectCardBody
            }
        }
        .task(id: activeLookId) {
            await loadPersistedSketchesForActiveLook()
        }
        .onChange(of: selectedPickerSketches) { _, newItems in
            handlePickerChange(newItems)
        }
    }

    // MARK: - Fill column (iPad Design stage)

    private var flexibleCanvasBody: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)

            GeometryReader { geo in
                let pad: CGFloat = 18
                let inner = CGSize(
                    width: max(geo.size.width - pad * 2, 60),
                    height: max(geo.size.height - pad * 2, 60)
                )
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.coulerCream)

                    ForEach($sketches) { $sketch in
                        SketchItem(canvasSize: inner, sketches: $sketch) {
                            sketches.removeAll { $0.id == sketch.id }
                        }
                    }
                }
                .frame(width: inner.width, height: inner.height)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(pad)
            }

            importButton
                .padding(.top, 30)
                .padding(.trailing, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Aspect card (compact)

    private var aspectCardBody: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white)
                .shadow(radius: 5)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            GeometryReader { geo in
                let inner = CGSize(
                    width: max(geo.size.width - 44, 100),
                    height: max(geo.size.height - 44, 100)
                )
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.coulerCream)

                    ForEach($sketches) { $sketch in
                        SketchItem(canvasSize: inner, sketches: $sketch) {
                            sketches.removeAll { $0.id == sketch.id }
                        }
                    }
                }
                .frame(width: inner.width, height: inner.height)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(22)

            importButton
                .padding(.top, 26)
                .padding(.trailing, 14)
        }
        .aspectRatio(outerAspect, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    private var importButton: some View {
        PhotosPicker(selection: $selectedPickerSketches, matching: .images) {
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .medium))
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .overlay(
                    Capsule()
                        .stroke(Color.black, lineWidth: 1)
                )
        }
        .foregroundStyle(.black)
        .accessibilityLabel("Import sketch")
    }

    private func loadPersistedSketchesForActiveLook() async {
        guard let cid = collectionId, let lid = activeLookId else {
            await MainActor.run {
                sketches = []
            }
            return
        }

        guard authManager.currentUserId != nil else {
            await MainActor.run {
                sketches = []
            }
            return
        }

        do {
            let media = try await DatabaseService.shared.fetchMedia(forLook: lid)
            let sketchItems = media.filter { $0.type == .sketch }.sorted { $0.sortOrder < $1.sortOrder }
            var loaded: [UserSketches] = []
            var stagger: CGFloat = 0
            for m in sketchItems {
                guard let url = try? await StorageService.shared.displayURL(forSketchMedia: m) else { continue }
                let (data, resp) = try await URLSession.shared.data(from: url)
                guard (resp as? HTTPURLResponse)?.statusCode ?? 200 < 400,
                      let uiImage = UIImage(data: data)
                else { continue }

                let x = 300 + stagger * 24
                let y = 300 + stagger * 18
                stagger += 1
                loaded.append(
                    UserSketches(
                        image: Image(uiImage: uiImage),
                        position: CGPoint(x: x, y: y)
                    )
                )
            }
            await MainActor.run {
                sketches = loaded
            }
        } catch {
            await MainActor.run {
                sketches = []
            }
        }
    }

    private func handlePickerChange(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        let lookSnapshot = activeLookId
        let collectionSnapshot = collectionId

        Task {
            for item in items {
                guard let data = try? await item.loadTransferable(type: Data.self),
                      let uiImage = UIImage(data: data)
                else { continue }

                let nextIndex = await MainActor.run { sketches.count }
                let pos = CGPoint(x: 260 + CGFloat(nextIndex) * 32, y: 240 + CGFloat(nextIndex) * 26)
                let newPhoto = UserSketches(
                    image: Image(uiImage: uiImage),
                    position: pos
                )
                await MainActor.run {
                    sketches.append(newPhoto)
                }
                if let lid = lookSnapshot, let cid = collectionSnapshot {
                    await persistSketchJPEG(uiImage, lookId: lid, collectionId: cid)
                }
            }
            await MainActor.run {
                selectedPickerSketches = []
            }
        }
    }

    private func persistSketchJPEG(_ uiImage: UIImage, lookId: UUID, collectionId: UUID) async {
        guard let uid = authManager.currentUserId else { return }
        guard let jpeg = uiImage.jpegData(compressionQuality: 0.88) else { return }

        let path = StorageService.storagePath(userId: uid, collectionId: collectionId)
        do {
            let urlString = try await StorageService.shared.uploadPhoto(
                bucket: .sketches,
                path: path,
                data: jpeg
            )
            let existing = try await DatabaseService.shared.fetchMedia(forLook: lookId)
            let nextOrder = (existing.map(\.sortOrder).max() ?? -1) + 1

            let media = Media(
                id: UUID(),
                collectionId: collectionId,
                lookId: lookId,
                type: .sketch,
                url: urlString,
                caption: path,
                sortOrder: nextOrder,
                uploadedBy: uid,
                createdAt: Date()
            )
            _ = try await DatabaseService.shared.createMedia(media)
        } catch {
            #if DEBUG
            print("DrawingCanvasView: sketch upload/createMedia failed:", error)
            #endif
        }
    }
}

#Preview {
    DrawingCanvasView(expandsToFillContainer: false)
        .environment(AuthManager(service: SupabaseAuthService()))
}
