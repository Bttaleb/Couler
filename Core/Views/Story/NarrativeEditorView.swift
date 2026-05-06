//
//  NarrativeEditorView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct NarrativeView: View {
    @AppStorage("narrative") public var narrative: String = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)

            if narrative.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("Write your collection narrative here...")
                    .foregroundStyle(.gray.opacity(0.7))
                    .padding(.horizontal, 22)
                    .padding(.top, 26)
                    .allowsHitTesting(false)
            }

            TextEditor(text: $narrative)
                .scrollContentBackground(.hidden)
                .focused($isFocused)
                .padding(18)
                .font(.system(size: 16))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isFocused = false }
            }
        }
    }
}

#Preview {
    NarrativeView()
}
