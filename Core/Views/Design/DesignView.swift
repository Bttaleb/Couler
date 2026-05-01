//
//  DesignView.swift
//  Couler
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct DesignView: View {
    @State private var selectedLookID: UUID?
    @State private var looksViewModel: LooksViewModel
    @Binding var path: [CollectionStep]

    init(collectionId: UUID, path: Binding<[CollectionStep]>) {
        self._path = path
        _looksViewModel = State(initialValue: LooksViewModel(collectionId: collectionId))
    }  // init ending brace

    var body: some View {
        ZStack {
            Color("coulerCream")
                .ignoresSafeArea()
            VStack {
                MainHeaderView(seasonName: "", path: $path)
                HStack(spacing: 50) {
                    LooksListView(viewModel: looksViewModel, selectedLookId: $selectedLookID)
                    DrawingCanvasView()
                        .padding(.top, 115)
                    DesignNotesCardView(viewModel: looksViewModel, lookId: UUID())
                        .frame(height: 400)
                }  // hstack ending brace
            }  // vstack ending brace
        }  // zstack ending brace
    }  // var body ending brace
}  // struct ending brace

#Preview {
    @Previewable @State var path: [CollectionStep] = [.story, .design]
    DesignView(collectionId: UUID(), path: $path)
}
