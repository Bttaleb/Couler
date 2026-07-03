//
//  NarrativeEditorView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct NarrativeView: View {
    @FocusState private var isFocused: Bool
    @Binding var collection: Collection
    @State private var draft: String = ""
    @State private var error: String?
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)

            if draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { // Placeholder Text
                Text("Write your collection narrative here...")
                    .foregroundStyle(.gray.opacity(0.7))
                    .padding(.horizontal, 22)
                    .padding(.top, 26)
                    .allowsHitTesting(false)
            }

            TextEditor(text: $draft) // Text Editor for Narrative
                .scrollContentBackground(.hidden)
                .focused($isFocused)
                .padding(18)
                .font(.system(size: 16))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar { // Done Button
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isFocused = false }
            }
        }
        .task(id: collection.id) { loadDraft() }
        .onChange(of: isFocused) { _, focused in
            if !focused { Task { await saveIfChanged() } }
        }
    }
    
    private func loadDraft() {
        draft = collection.narrative ?? ""
    }
    
    private func saveIfChanged() async {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextValue: String? = trimmed.isEmpty ? nil : trimmed
        if collection.narrative == nextValue { return }
        collection.narrative = nextValue
        collection.updatedAt = Date()
        do { 
            try await DatabaseService.shared.updateCollection(collection)
        } catch {
            print("DEBUG: saveIfChanged FAILED — \(error)")
        }
    }
}

#Preview {
    NarrativeView(collection: .constant(Collection(id: UUID(), userId: UUID(), name: "Preview", status: .draft)))
}
