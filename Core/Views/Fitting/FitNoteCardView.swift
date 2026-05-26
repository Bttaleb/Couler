//
//  FitNoteCardView.swift
//  Atelier
//
//  A single labeled note row. Label ABOVE the field, field starts empty.
//

import SwiftUI

struct FitNoteCardView: View {
    let area: String
    @Binding var note: String
    var isReadOnly: Bool = false
    var characterLimit: Int = FittingConstants.noteCharacterLimit

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(area)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuthFormColors.ink)
                Spacer()
                if !isReadOnly {
                    Text("\(note.count)/\(characterLimit)")
                        .font(.caption2)
                        .foregroundStyle(AuthFormColors.muted)
                }
            }

            Group {
                if isReadOnly {
                    Text(note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "—" : note)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    TextField("", text: $note, axis: .vertical)
                }
            }
            .lineLimit(1...5)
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
    @Previewable @State var note = ""
    FitNoteCardView(area: "Fit issue:", note: $note)
        .padding()
        .background(AuthFormColors.page)
}

#Preview("With text") {
    @Previewable @State var note = "Shoulders sit a touch wide. Take in 1cm."
    FitNoteCardView(area: "Fit issue:", note: $note)
        .padding()
        .background(AuthFormColors.page)
}

#Preview("Read-only") {
    FitNoteCardView(
        area: "Proportion:",
        note: .constant("Waist sits high — drop 1cm."),
        isReadOnly: true
    )
    .padding()
    .background(AuthFormColors.page)
}
