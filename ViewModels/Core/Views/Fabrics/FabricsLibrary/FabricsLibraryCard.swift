//
//  FabricLibraryCard.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/2/26.
//


import SwiftUI

struct FabricsLibraryCard: View {
    let bankFabrics: [Fabric]
    let onOpenLibrary: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            if bankFabrics.isEmpty {
                Text("No fabrics in your bank yet — open the library and tap + on a swatch.")
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(bankFabrics, id: \.id) { fabric in
                            row(for: fabric)
                        }
                    }
                }
                .frame(minHeight: 120, maxHeight: 280)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        )
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Fabric Library")
                    .font(.title3.bold())
                    .foregroundStyle(AuthFormColors.ink)
                    .fontWidth(.expanded)
                Text("tap here to open your fabric library and drag them to your bank below")
                    .font(.caption)
                    .fontWeight(.light)
                    .foregroundStyle(AuthFormColors.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Button(action: onOpenLibrary) {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.body.weight(.medium))
                    .foregroundStyle(AuthFormColors.ink)
                    .padding(10)
                    .background(Circle().strokeBorder(AuthFormColors.secondaryStroke, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open full fabric library")
        }
    }

    private func row(for fabric: Fabric) -> some View {
        HStack(spacing: 12) {
            swatch(for: fabric)
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(fabric.name)
                    .font(.headline)
                    .foregroundStyle(AuthFormColors.ink)
                Text("\(fabric.material) · \(fabric.weight.rawValue.capitalized)")
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted)
            }
            Spacer()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(AuthFormColors.inputFill))
    }

    @ViewBuilder
    private func swatch(for fabric: Fabric) -> some View {
        if let hex = fabric.swatchColorHex, let tint = Color(swatchARGBHex: hex) {
            RoundedRectangle(cornerRadius: 8)
                .fill(tint)
        } else if let urlStr = fabric.imageUrl, let url = URL(string: urlStr) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .empty:
                    fallbackColorSwatch(for: fabric.material)
                case .failure:
                    fallbackColorSwatch(for: fabric.material)
                @unknown default:
                    fallbackColorSwatch(for: fabric.material)
                }
            }
        } else {
            fallbackColorSwatch(for: fabric.material)
        }
    }

    private func fallbackColorSwatch(for material: String) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(FabricSwatchFallback.color(forMaterial: material))
    }
}

#Preview {
    FabricsLibraryCard(
        bankFabrics: [
            Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy, notes: nil),
            Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy, notes: nil),
            Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy, notes: nil),
            Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy, notes: nil),
        ],
        
        onOpenLibrary: {}
    )
    .frame(width: 320)
    .padding()
}
