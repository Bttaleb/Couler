//
//  StoryView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct StoryView: View {
    var body: some View {
        NavigationStack {
            Text("TELL YOUR STORY VIEW")
        } // navstack ending brace
        .navigationBarBackButtonHidden()
    } // var body ending brace
} // struct ending brace

#Preview {
    StoryView()
}
