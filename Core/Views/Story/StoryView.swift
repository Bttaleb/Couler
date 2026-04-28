//
//  StoryView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct StoryView: View {
    @State private var currentStep: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color.coulerCream
                    .ignoresSafeArea()
                VStack {
                    MainHeaderView(seasonName: "", currentStep: $currentStep)
                    MoodboardView(currentStep: $currentStep)
                } // vstack ending brace
            } // zstack ending brace
        } // nav stack ending brace
    } // var body ending brace
} // main struct ending brace
   
#Preview {
    @Previewable @State var currentStep = 0
    StoryView()
}
