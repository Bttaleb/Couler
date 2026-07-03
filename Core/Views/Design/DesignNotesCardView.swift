//
//  DesignNotesCardView.swift
//  Atelier
//
//  Created by Abdallah Hussein on 4/23/26.
//
//  Reusable notes card bound to Look.designerNotes.
//  Shown in the Design screen and again in Final Approval —
//  same card, same look, same Supabase row.
//

import SwiftUI

struct DesignNotesCardView: View {
    @Bindable var viewModel: LooksViewModel
    let lookId: UUID

    @State private var draft: String = ""
    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private var look: Look? {
        viewModel.looks.first(where: { $0.id == lookId })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Sketches and Designs Notes:")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(DesignNotesPalette.ink)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(DesignNotesPalette.field)
                    .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 4)


                if draft.isEmpty && !isFocused {
                    Text("Document the process using the tools below")
                        .font(.callout)
                        .fontWeight(.light)
                        .foregroundStyle(DesignNotesPalette.ink.opacity(0.4))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $draft)
                    .font(.callout)
                    .foregroundStyle(DesignNotesPalette.ink)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .focused($isFocused)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .frame(maxWidth: .infinity, minHeight: 120, maxHeight: .infinity)
            .onChange(of: isFocused) { _, focused in
                if !focused { Task { await saveIfChanged() } }
            } // on change ending brce
        } // vstack ending brace
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: DesignNotesPalette.cardRadius)
                .fill(DesignNotesPalette.card)
                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 4)
        )
        .task(id: lookId) { loadDraft() }
        .onChange(of: isFocused) { _, focused in
            if !focused { Task { await saveIfChanged() } }
        }
    }

    private func loadDraft() {
        draft = look?.designerNotes ?? ""
    }

    private func saveIfChanged() async {
        guard var current = look else { return }
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextValue: String? = trimmed.isEmpty ? nil : trimmed
        if current.designerNotes == nextValue { return }
        current.designerNotes = nextValue
        current.updatedAt = Date()
        await viewModel.updateLook(current)
    }
}

private enum DesignNotesPalette {
    static let card = Color.white
    static let field = Color(red: 243 / 255, green: 239 / 255, blue: 229 / 255)
    static let ink = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
    static let cardRadius: CGFloat = 16
}

#Preview("Editable · empty") {
    let vm = LooksViewModel(collectionId: UUID())
    vm.isPreview = true
    vm.isLoading = false
    let seed = Look(collectionId: UUID(), name: "Look 01")
    vm.looks = [seed]
    return DesignNotesCardView(viewModel: vm, lookId: seed.id)
        .frame(width: 310, height: 293)
        .padding()
}

