//
//  SharedTipkitsSection.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/27/26.
//

import SwiftUI

struct SharedTipkitsSection: View {
    let collectionId: UUID
    let exports: [SavedTipkitExport]
    var onShare: (URL) -> Void

    var body: some View {
        Group {
            if !exports.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Shared tipkits")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(AuthFormColors.ink)

                    Text("PDFs exported from look review appear here for this collection.")
                        .font(.caption)
                        .foregroundStyle(AuthFormColors.muted)

                    VStack(spacing: 10) {
                        ForEach(exports) { export in
                            row(for: export)
                        }
                    }
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.white)
                )
            }
        }
    }

    private func row(for export: SavedTipkitExport) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.richtext")
                .font(.title3)
                .foregroundStyle(AuthFormColors.ink)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(export.lookName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuthFormColors.ink)
                Text(export.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(AuthFormColors.muted)
            }

            Spacer(minLength: 8)

            Button {
                if let url = TipkitExportStore.shared.fileURL(for: export, collectionId: collectionId) {
                    onShare(url)
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuthFormColors.ink)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(AuthFormColors.inputFill))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AuthFormColors.inputFill.opacity(0.55))
        )
    }
}
