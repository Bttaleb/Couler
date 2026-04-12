//
//  FabricsLibView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.:
//

import Foundation
import SwiftUI

struct FabricsLibView: View {
    @State private var viewModel = FabricsViewModel(
        userId: UUID()
    )
    @State private var isShowingSheet = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.fabrics, id: \.id) { fabric in
                    Text(fabric.name)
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
                Text(
                    "Sheet"
                )
            }
        }
    }
}

#Preview {
    FabricsLibView()
}
