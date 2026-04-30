// Make a new Look
// User taps "+" in CollectionDetailView
// Input: Empty Form
// Output: Inserts a new DB row, dismisses
import Foundation
import SwiftUI

struct LookCreateView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthManager.self) private var authManager

    let viewModel: LooksViewModel

    @State private var errorMessage: String? = nil
    @State private var name = ""
    @State private var designerNotes = ""
    @State private var isSaving = false

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !isSaving
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let msg = errorMessage {
                        Text(msg)
                            .foregroundStyle(.red)
                            .font(.footnote)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    field(label: "Look Name", text: $name)
                    field(label: "Designer's Notes (optional)", text: $designerNotes)
                    buttonRow
                }
            }
            .navigationTitle("New Look")
        }
    }

    private var buttonRow: some View {
        HStack(spacing: 16) {
            Button {
                dismiss()
            } label: {
                Text("Cancel")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(Color.black)
                    .background(Color.coulerCream)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Button {
                save()
            } label: {
                Text(isSaving ? "Saving..." : "Create Look")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(Color.white)
                    .background(canSave ? Color.black : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!canSave)
        }
    }
    
    private func save() {
           guard let uid = authManager.currentUserId else {
               print("DEBUG: save() bailed — authManager.currentUserId is nil")
               return
           }
           isSaving = true
           Task {
               await viewModel.createLook(
                   name: name,
                   designerNotes: designerNotes.isEmpty ? nil : designerNotes,
               )
               isSaving = false
               dismiss()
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

#Preview {
    LookCreateView(viewModel: LooksViewModel(collectionId: UUID()))
        .environment(AuthManager(service: SupabaseAuthService()))
}
