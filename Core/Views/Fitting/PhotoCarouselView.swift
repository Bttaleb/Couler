//
//  PhotoCarouselView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//


import SwiftUI

struct PhotoCarouselView: View {
    let media: [Media]
    var localImages: [UIImage] = []
    /// Fills the carousel chrome (cream / soft grey inside the fitting white studio card).
    var surfaceBackground: Color = Color.white
    var cornerRadius: CGFloat = 24
    /// Hi-fi carousel shows placeholder pagination even before any uploads.
    var showDotsWhenEmpty: Bool = false
    var onAddTapped: () -> Void = {}

    @State private var currentIndex: Int = 0

    private var totalCount: Int { media.count + localImages.count }
    private var hasContent: Bool { totalCount > 0 }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if hasContent {
                    carousel
                } else {
                    emptyState
                }
            }

            if !hasContent, showDotsWhenEmpty {
                decorativePageDots
            }
        }
        .background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(surfaceBackground)
        )
        .onChange(of: totalCount) { _, newCount in
            if currentIndex >= newCount && newCount > 0 {
                currentIndex = newCount - 1
            }
        }
    }

    private var emptyState: some View {
        Button(action: onAddTapped) {
            VStack(spacing: 18) {
                Spacer(minLength: 16)

                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(red: 0.93, green: 0.91, blue: 0.87))
                    .frame(width: 112, height: 112)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.title)
                            .foregroundStyle(AuthFormColors.muted)
                    }

                VStack(spacing: 4) {
                    Text("Photo / Video")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuthFormColors.ink)
                    Text("Tap to add fitting photos")
                        .font(.caption)
                        .foregroundStyle(AuthFormColors.muted)
                }

                Spacer(minLength: 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
    }

    private var decorativePageDots: some View {
        HStack(spacing: 8) {
            ForEach(0 ..< 3, id: \.self) { _ in
                Circle()
                    .fill(AuthFormColors.muted.opacity(0.3))
                    .frame(width: 6, height: 6)
            }
        }
        .padding(.bottom, 16)
    }


    private var carousel: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentIndex) {
                // Persisted Media items first
                ForEach(Array(media.enumerated()), id: \.offset) { index, item in
                    mediaView(for: item)
                        .tag(index)
                }
                // Then local UIImages (un-uploaded picks)
                ForEach(Array(localImages.enumerated()), id: \.offset) { index, image in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .tag(media.count + index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            if totalCount > 1 {
                HStack(spacing: 8) {
                    ForEach(0..<totalCount, id: \.self) { index in
                        Circle()
                            .fill(
                                index == currentIndex
                                    ? AuthFormColors.ink
                                    : AuthFormColors.muted.opacity(0.3)
                            )
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.vertical, 16)
            }

            // Floating "+" overlay so user can add MORE photos once one exists
            // (the empty state's button only shows when no photos exist)
        }
        .overlay(alignment: .topTrailing) {
            Button(action: onAddTapped) {
                Image(systemName: "plus")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(AuthFormColors.ink.opacity(0.8)))
            }
            .buttonStyle(.plain)
            .padding(16)
        }
    }

    // MARK: - Single Media item (URL-based)

    @ViewBuilder
    private func mediaView(for item: Media) -> some View {
        if item.type == .video {
            videoPlaceholder
        } else {
            AsyncImage(url: URL(string: item.url)) { phase in
                switch phase {
                case .success(let image):
                    image.resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                case .empty:
                    Color(red: 0.95, green: 0.93, blue: 0.88)
                case .failure:
                    Image(systemName: "photo")
                        .font(.title)
                        .foregroundStyle(AuthFormColors.muted)
                @unknown default:
                    EmptyView()
                }
            }
            .clipped()
        }
    }

    private var videoPlaceholder: some View {
        ZStack {
            Color.black.opacity(0.85)
            Image(systemName: "play.fill")
                .font(.largeTitle)
                .foregroundStyle(.white)
        }
    }
}

// MARK: - Preview

#Preview {
    PhotoCarouselView(media: [], localImages: [])
        .frame(width: 400, height: 560)
        .padding()
        .background(AuthFormColors.page)
}
