//  LooksDetailView.swift
//  Atelier
//
// View/Work on existing Look
// User taps an existing Look card
// Input: A specific look
// Output: Show its garments, lets user add/edit them
//

import Foundation
import SwiftUI

struct LooksDetailView: View {
    @State private var viewModel: GarmentsViewModel
    @State private var isShowingSheet = false
    let look: Look

    init(look: Look) {
        self.look = look
        print("LD init lookdId = \(look.id)")
        self._viewModel = State(initialValue: GarmentsViewModel(looksId: look.id))
    }

    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.garments.isEmpty {
                EmptyStateView(
                    systemImage: "scissors", title: "No garments yet",
                    message: "Add the pieces that make up \(look.name)",
                    buttonLabel: "New Garment",
                    action: { isShowingSheet = true }
                )
            } else {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 150)),
                    GridItem(.adaptive(minimum: 150)),
                ]) {
                    ForEach(viewModel.garments, id: \.id) { garment in
                        NavigationLink {
                            GarmentsDetailView(garment: garment)
                        } label: {
                            Text(garment.name ?? "Untitled")
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(10)
            }
        }
        .navigationTitle(look.name)
        .task { await viewModel.loadGarment() }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("+") { isShowingSheet = true }
            }
        }
        .sheet(isPresented: $isShowingSheet) {
            GarmentsCreateView(viewModel: viewModel)
        }
    }
}
