//
//  LookReviewCard.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct LookReviewCard: View {
    let lookName: String
    let thumbnailURL: String?
    let garmentCount: Int
    let linkedFabricCount: Int
    let status: Garment.FittingStatus
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                thumbnail

                VStack(alignment: .leading, spacing: 3) {
                    Text(lookName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuthFormColors.ink)

                    Text("\(garmentCount) garments · \(linkedFabricCount) linked")
                        .font(.caption2)
                        .foregroundStyle(AuthFormColors.muted)
                }

                statusPill
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var thumbnail: some View {
        Color.clear
            .aspectRatio(4 / 5, contentMode: .fit)
            .overlay {
                thumbnailImage
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    @ViewBuilder
    private var thumbnailImage: some View {
        if let urlStr = thumbnailURL, let url = URL(string: urlStr) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .empty, .failure:
                    placeholderTile
                @unknown default:
                    placeholderTile
                }
            }
        } else {
            placeholderTile
        }
    }

    private var placeholderTile: some View {
        ZStack {
            AuthFormColors.inputFill
            Image(systemName: "rectangle.dashed")
                .font(.title2)
                .foregroundStyle(AuthFormColors.muted.opacity(0.5))
        }
    }


    private var statusPill: some View {
        HStack(spacing: 6) {
            if status == .approved {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.semibold))
            }
            Text(statusLabel)
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(AuthFormColors.ink)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Capsule().fill(statusColor))
    }

    private var statusLabel: String {
        switch status {
        case .needsWork: return "Needs Work"
        case .pending: return "Pending"
        case .approved: return "Approved"
        }
    }

    private var statusColor: Color {
        switch status {
        case .needsWork: return Color(red: 0.96, green: 0.71, blue: 0.62)
        case .pending:   return Color(red: 0.85, green: 0.78, blue: 0.55)
        case .approved:  return Color(red: 0.69, green: 0.81, blue: 0.69)
        }
    }
}




#Preview("Adaptive grid") {
    LazyVGrid(
        columns: [GridItem(.adaptive(minimum: 200, maximum: 240), spacing: 16)],
        alignment: .leading,
        spacing: 16
    ) {
        LookReviewCard(lookName: "Look 01", thumbnailURL: nil, garmentCount: 3, linkedFabricCount: 3, status: .approved)
        LookReviewCard(lookName: "Look 02", thumbnailURL: nil, garmentCount: 5, linkedFabricCount: 2, status: .pending)
        LookReviewCard(lookName: "Look 03", thumbnailURL: nil, garmentCount: 4, linkedFabricCount: 4, status: .needsWork)
        LookReviewCard(lookName: "Look 04", thumbnailURL: nil, garmentCount: 2, linkedFabricCount: 1, status: .approved)
    }
    .padding(20)
    .background(AuthFormColors.page)
}
