//
//  FitNoteCardView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//
//  A single labeled note row. Label ABOVE the field, field starts empty.
//

import SwiftUI

struct FitNoteCardView: View {
    let area: String
    @Binding var note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Label above
            Text(area)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)

            // Empty text field below
            TextField("", text: $note, axis: .vertical)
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

#Preview("Three stacked") {
    @Previewable @State var fit = ""
    @Previewable @State var prop = ""
    @Previewable @State var fabric = ""

    VStack(spacing: 18) {
        FitNoteCardView(area: "Fit issue:", note: $fit)
        FitNoteCardView(area: "Proportion:", note: $prop)
        FitNoteCardView(area: "Fabric Behavior:", note: $fabric)
    }
    .padding()
    .background(AuthFormColors.page)
}
