import Foundation
import SwiftUI

struct GarmentsDetailView: View {
    @State private var viewModel: GarmentFabricsViewModel
    @State private var isShowingFabricPicker = false
    let garment: Garment

    init(garment: Garment) {
        self.garment = garment
        self._viewModel = State(initialValue: GarmentFabricsViewModel(garmentId: garment.id))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(garment.name ?? "Untitled")
                    .font(.largeTitle)
                Text(garment.type?.rawValue ?? "-")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()

            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.fabrics.isEmpty {
                EmptyStateView(
                    systemImage: "square.grid.2x2",
                    title: "No fabrics linked",
                    message: "Link fabrics from your library to this garment",
                    buttonLabel: "Link Fabric",
                    action: { isShowingFabricPicker = true }
                )
            } else {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 150)),
                    GridItem(.adaptive(minimum: 150)),
                ]) {
                    ForEach(viewModel.fabrics, id: \.id) { fabric in
                        FabricsCardView(fabric: fabric)
                    }
                }
                .padding()
            }
        }
        .navigationTitle(garment.name ?? "Garment")
        .task { await viewModel.loadFabrics() }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Link") { isShowingFabricPicker = true }
            }
        }
        .sheet(isPresented: $isShowingFabricPicker) {
            Text("TODO: fabric picker")
        }
    }
}
