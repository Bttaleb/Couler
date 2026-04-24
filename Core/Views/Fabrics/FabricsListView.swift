//
//  FabricsListView.swift
//  Atelier
//
//  Created by Abdallah Hussein on 4/23/26.
//
//  Left rail of the Fabrics stage.
//  Read-only list of looks. Each row shows a sketch thumbnail
//  and a "N garments · M linked" subtitle.
//

import SwiftUI

struct FabricLooksListView: View {
    @Bindable var viewModel: FabricLooksViewModel
    @Binding var selectedLookId: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                Spacer()
            } else {
                List {
                    Section {
                        ForEach(viewModel.rows) { row in
                            rowView(for: row)
                        }
                    } header: {
                        Text("LOOKS")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(.coulerGray)
                            .padding(.leading, 4)
                            .padding(.bottom, 6)
                            .padding(.top,1)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .padding(.top, -5)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: FabricRailPalette.cardRadius)
                .fill(FabricRailPalette.card)
                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 4)
        )
        .padding(8)
        .frame(maxWidth: 220, maxHeight: .infinity, alignment: .topLeading)
        .task {
            await viewModel.load()
            if selectedLookId == nil {
                selectedLookId = viewModel.rows.first?.id
            }
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { viewModel.error != nil },
                set: { if !$0 { viewModel.error = nil } }
            )
        ) {
            Button("OK") { viewModel.error = nil }
        } message: {
            Text(viewModel.error ?? "")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("FABRIC\nSELECTION")
                .font(.system(.title3, design: .default).weight(.bold))
                .fontWidth(.expanded)
                .foregroundStyle(FabricRailPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("Select a look below to begin linking fabrics to each garment")
                .font(.caption).fontWeight(.light)
                .foregroundStyle(FabricRailPalette.ink.opacity(0.55))
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)
    }

    @ViewBuilder
    private func rowView(for row: FabricLookRow) -> some View {
        FabricLookRowView(
            row: row,
            isSelected: selectedLookId == row.id,
            onTap: { selectedLookId = row.id }
        )
        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}

//Row

private struct FabricLookRowView: View {
    let row: FabricLookRow
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                thumbnail

                VStack(alignment: .leading, spacing: 2) {
                    Text(row.look.name)
                        .font(.callout.weight(.medium))
                        .foregroundStyle(isSelected ? .white : FabricRailPalette.ink)
                    Text("\(row.garmentCount) garments · \(row.linkedCount) linked")
                        .font(.system(size: 9, weight: .regular))
                        .foregroundStyle(
                            isSelected
                                ? Color.white.opacity(0.65)
                                : FabricRailPalette.ink.opacity(0.5)
                        )
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? FabricRailPalette.rowActive : FabricRailPalette.rowIdle)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var thumbnail: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(FabricRailPalette.thumbBackground)

            if let urlString = row.thumbnailURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .empty:
                        ProgressView().scaleEffect(0.6)
                    case .failure:
                        Image(systemName: "photo")
                            .foregroundStyle(FabricRailPalette.ink.opacity(0.3))
                    @unknown default:
                        EmptyView()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                Image(systemName: "photo")
                    .foregroundStyle(FabricRailPalette.ink.opacity(0.3))
            }
        }
        .frame(width: 42, height: 56)
    }
}

//Palette

private enum FabricRailPalette {
    static let page = Color(red: 243 / 255, green: 239 / 255, blue: 229 / 255)
    static let card = Color.white
    static let rowIdle = Color(red: 232 / 255, green: 225 / 255, blue: 210 / 255)
    static let rowActive = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
    static let ink = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
    static let thumbBackground = Color(red: 232 / 255, green: 225 / 255, blue: 210 / 255)

    static let cardRadius: CGFloat = 16
}
//EX
#Preview("Rail · populated") {
    @Previewable @State var selected: UUID? = nil
    let vm = FabricLooksViewModel(collectionId: UUID())
    vm.isPreview = true
    vm.isLoading = false
    vm.rows = [
        FabricLookRow(
            look: Look(collectionId: UUID(), name: "Look 01"),
            thumbnailURL: nil,
            garmentCount: 3,
            linkedCount: 1
        ),
    ]
    return FabricLooksListView(viewModel: vm, selectedLookId: $selected)
        .frame(width: 220, height: 760)
}

#Preview("Rail · empty") {
    @Previewable @State var selected: UUID? = nil
    let vm = FabricLooksViewModel(collectionId: UUID())
    vm.isPreview = true
    vm.isLoading = false
    return FabricLooksListView(viewModel: vm, selectedLookId: $selected)
        .frame(width: 220, height: 760)
}
