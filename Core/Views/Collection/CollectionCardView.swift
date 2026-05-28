import Foundation
import SwiftUI

struct CollectionCardView: View {
    let collection: Collection
    private var coverColor: Color {
        guard let hex = collection.coverColorHex,
            let parsed = Color(swatchARGBHex: hex)
        else {
            return Color(.systemGray6)
        }
        return parsed
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(coverColor)
                .frame(maxWidth: .infinity)
                .frame(height: 152)
                .clipped()

            VStack(alignment: .leading, spacing: 6) {
                Text(collection.name)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if let season = collection.season, !season.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(season)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.black.opacity(0.07), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 8, y: 3)
    }
}
