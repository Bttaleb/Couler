import Foundation
import SwiftUI

struct CollectionCreateView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var season = ""
    @State private var narrative = ""

    let viewModel: CollectionsViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Fall/Winter 2026", text: $name)
                }
                Section("Season (optional)") {
                    TextField("FW26", text: $season)
                }
                Section("Narrative (optional)") {
                    TextField("What's the story?", text: $narrative, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        guard let uid = authManager.currentUserId else { return }
        Task {
            await viewModel.createCollection(
                name: name, season: season.isEmpty ? nil : season,
                narrative: narrative.isEmpty ? nil : narrative, userId: uid)
            dismiss()
        }
    }
}

#Preview {
    CollectionCreateView(viewModel: CollectionsViewModel())
        .environment(AuthManager(service: SupabaseAuthService()))
}
