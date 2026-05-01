//
//  DesignVIew.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct DesignView: View {
    @State private var selectedLookID: UUID?
    @State private var looksViewModel: LooksViewModel

    
    init(collectionId: UUID) {
        _looksViewModel = State(initialValue: LooksViewModel(collectionId: collectionId))
    }
    var body: some View {
        ZStack {
            Color("coulerCream")
                .ignoresSafeArea()
            HStack (spacing: 50) {
                LooksListView(viewModel: looksViewModel, selectedLookId: $selectedLookID)
                DrawingCanvasView()
                    .padding(.top, 115)
                DesignNotesCardView(viewModel: looksViewModel, lookId: UUID())
                    .frame(height: 400)
            } // hstack ending brace
        } // zstack ending brace
    }
}
#Preview{
    let collectionId = UUID()
    return DesignView(collectionId: collectionId)
    }
