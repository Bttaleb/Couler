import Foundation
import SwiftUI

//Mini card modal that sits in the top right corner of the right stack

struct FabricsLibraryCard: View {
    let viewModel: FabricsViewModel
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            ForEach(viewModel.fabrics.prefix(4), id: \.id) { fabric in
                row(for: fabric)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
        )
    }
    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Fabric Library").font(.title3.bold())
                Text("Tap to enlarge")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Button(action: onTap) {
                Image(systemName: "scribble.variable")
                    .padding(8)
                    .background(Circle().stroke(Color.gray.opacity(0.4)))
            }
        }
    }

    private func row(for fabric: Fabric) -> some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(swatchColor(for: fabric.material))
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(fabric.name).font(.headline)
                Text("\(fabric.material) · \(fabric.weight.rawValue.capitalized)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.coulerCream))
    }

    func swatchColor(for material: String) -> Color {
        switch material.lowercased() {
        case "wool": return Color(red: 0.45, green: 0.35, blue: 0.25)
        case "silk": return Color(red: 0.92, green: 0.88, blue: 0.78)
        case "cotton": return Color(red: 0.87, green: 0.82, blue: 0.72)
        case "linen": return Color(red: 0.82, green: 0.76, blue: 0.65)
        case "leather": return Color(red: 0.30, green: 0.20, blue: 0.15)
        default: return Color.gray.opacity(0.3)
        }
    }
}

#Preview {
    let vm = FabricsViewModel()
    vm.fabrics = [
        Fabric(
            userId: UUID(), name: "Crepe de Chine", material: "Silk", weight: .light, notes: nil),
        Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy, notes: nil),
        Fabric(
            userId: UUID(), name: "Silk Charmeuse", material: "Silk", weight: .light, notes: nil),
        Fabric(userId: UUID(), name: "Worsted Wool", material: "Wool", weight: .medium, notes: nil),
    ]
    return FabricsLibraryCard(viewModel: vm, onTap: {})
        .frame(width: 320)
        .padding()
}
