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
            Color("coulerCream").ignoresSafeArea()

            VStack(spacing: 0) {
                MainHeaderView(seasonName: "FW26 Collection", path: $path)
                    .frame(height: 80)

                HStack(alignment: .top, spacing: 20) {

                    LooksListView(viewModel: looksViewModel, selectedLookId: $selectedLookID)

                    VStack {
                        Spacer()
                        DrawingCanvasView()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 10)
                        Spacer()
                    }

                    VStack(spacing: 20) {
                        Spacer()
                        GarmentTagView()
                            .background(Color.white)
                            .cornerRadius(12)
                        DesignNotesCardView(viewModel: looksViewModel, lookId: selectedLookID ?? UUID())
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .cornerRadius(12)
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
    }
}

#Preview {
    @Previewable @State var path: [CollectionStep] = [.story, .design]
    DesignView(collectionId: UUID(), path: $path)
}
