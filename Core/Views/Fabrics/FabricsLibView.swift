//
//  FabricsLibView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.:
//

import Foundation
import SwiftUI

struct FabricsLibView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var viewModel = FabricsViewModel(
        userId: UUID()  // Library is a STATE -> View updates with the User's actions
    )
    @State private var isShowingSheet = false

    var body: some View {
        NavigationStack {  //In a view we have a navigation stack (clickable stack)
            List {  //The stack shows a list -> What are we showing in the list?
                ForEach(viewModel.fabrics, id: \.id) {  //For each fabric we have (using its id)
                    fabric in Text(fabric.name)  //Display its name
                }
                .onDelete { indexSet in
                    Task {
                        guard let index = indexSet.first else {
                            return
                        }
                        let fabric = viewModel.fabrics[index]
                        await viewModel
                            .deleteFabric(
                                fabric: fabric
                            )
                    }
                }
                .task {
                    await viewModel
                        .loadFabric()
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("+") {
                        isShowingSheet = true
                    }
                }
            }
            .sheet(
                isPresented: $isShowingSheet
            ) {
                FabricsDetailView(viewModel: viewModel)  // Pass the viewModel in the sheet
            }
        }
    }
}

#Preview {
    FabricsLibView()
}
