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
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .frame(maxWidth: 450, maxHeight: .infinity)
                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 4)
            
            if narrative.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("Write your collection narrative here...")
                    .foregroundStyle(.gray.opacity(0.7))
                    .padding(.horizontal, 25)
                    .padding(.top, 28)
                    .allowsHitTesting(false)
            } // if statement ending brace
            
            TextEditor(text: $narrative)
                .scrollContentBackground(.hidden)
                .focused($isFocused)
                .padding(20)
                .frame(maxWidth: 450, maxHeight: .infinity)
                .font(.system(size: 16))
        } // zstack ending brace
        
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isFocused = false }
            } // tool bar item group ending brace
        } // tool bar ending brace
    } // var body ending brace
} // struct ending brace

#Preview {
    NarrativeView()
}
