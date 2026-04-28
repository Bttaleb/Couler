import Foundation
import SwiftUI

struct FabricsLibraryFullView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isLibraryOpen = false
    @State private var searchText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Fabric Library").font(.title3.bold())
                    Text("Tap here to open...").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button { /* Open */
                } label: {
                    Image(systemName: "scribble")
                }
            }
            // content rows

        }
        .fullScreenCover(isPresented: $isLibraryOpen) {

        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        )
    }
}

#Preview {
    FabricsLibraryFullView()
}
