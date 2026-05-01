//
//  CustomNoteCardView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//



import SwiftUI

struct CustomNoteCardView: View {
    @Binding var area: String
    @Binding var note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(
                "",
                text: $area,
                prompt: Text("+ Add custom note")
                    .foregroundStyle(AuthFormColors.muted)
            )
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AuthFormColors.ink)
            .tint(AuthFormColors.ink)
            .autocorrectionDisabled()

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

#Preview("Empty (placeholder)") {
    @Previewable @State var area = ""
    @Previewable @State var note = ""

    CustomNoteCardView(area: $area, note: $note)
        .padding()
        .background(AuthFormColors.page)
}
