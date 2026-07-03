//
//  CustomNoteCardView.swift
//  Atelier
//

import SwiftUI

struct CustomNoteCardView: View {
    @Binding var title: String
    @Binding var note: String
    var onDelete: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField(
                    "",
                    text: $title,
                    prompt: Text("Note title")
                        .foregroundStyle(AuthFormColors.muted)
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)
                .tint(AuthFormColors.ink)
                .autocorrectionDisabled()

                if let onDelete {
                    Button(action: onDelete) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AuthFormColors.muted)
                    }
                    .buttonStyle(.plain)
                }
            }

            TextField("", text: $note, axis: .vertical)
                .lineLimit(1...4)
                .font(.subheadline)
                .foregroundStyle(AuthFormColors.ink)
                .tint(AuthFormColors.ink)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AuthFormColors.inputFill)
                )
        }
    }
}

#Preview("Empty") {
    @Previewable @State var title = ""
    @Previewable @State var note = ""

    CustomNoteCardView(title: $title, note: $note, onDelete: {})
        .padding()
        .background(AuthFormColors.page)
}
