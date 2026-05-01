//
//  StoryView.swift
//  Couler
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct StoryView: View {
    @Binding var path: [CollectionStep]

    var body: some View {
        ZStack {
            Color.coulerCream
                .ignoresSafeArea()
            VStack {
                MainHeaderView(seasonName: "", path: $path)
                MoodboardView(path: $path)
            }
        }
    }
}

#Preview {
    @Previewable @State var path: [CollectionStep] = [.story]
    StoryView(path: $path)
}
