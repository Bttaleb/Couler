//
//  DesignView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct DesignView: View {
    @State private var selectedLookID: UUID?
    @State private var looksViewModel: LooksViewModel
    @Binding var currentStep: Int

    init(collectionId: UUID, currentStep: Binding<Int>) {
        self._currentStep = currentStep
        _looksViewModel = State(initialValue: LooksViewModel(collectionId: collectionId))
    } // init ending brace
    
    var body: some View {
        NavigationStack {
                ZStack {
                    Color("coulerCream").ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        MainHeaderView(seasonName: "FW26 Collection", currentStep: $currentStep)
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
                            } // vstack ending brace
                            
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
                                
                            } // vstack ending brace
                        } // hstack ending brace
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    } // vstack ending brace
                } // zstack ending brace
        } // navstack ending brace
    } // var body ending brace
} // sttruct ending brace

#Preview {
    @Previewable @State var currentStep = 0
    let collectionId = UUID()
//    return DesignView(collectionId: collectionId)
    DesignView(collectionId: collectionId, currentStep: $currentStep)
}
