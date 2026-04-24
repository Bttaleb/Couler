//
//  NarrativeEditorView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct NarrativeView: View {
    @State var narrative: String = ""
    
    var body: some View {
        ZStack (alignment: .top) {
            TextField("Write your collection narrative here...", text: $narrative)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.coulerCream)
                        .frame(width: 480, height: 800)
                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 4)
                ) // background ending brace
                .frame(width: 440)
        } // zstack ending brace
    } // var body ending brace
} // struct ending brace

#Preview {
    NarrativeView()
}
