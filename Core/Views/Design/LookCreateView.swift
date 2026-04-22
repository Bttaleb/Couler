import Foundation
import SwiftUI

struct LookCreateView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    let viewModel: LooksViewModel

    @State private var name = ""
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    field(label: "Look Name", text: $name)
                }
            }
        }
    }
    private func field(label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).foregroundStyle(.coulerGray)
            TextField("", text: text)
                .padding(15)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.coulerCream))
        }
    }
}
