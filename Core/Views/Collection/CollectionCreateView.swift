import Foundation
import SwiftUI

struct CollectionCreateView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    let viewModel: CollectionsViewModel

    @State private var name = ""
    @State private var season = ""
    @State private var designerName = ""
    @State private var selectedColor: Color = .yellow
    @State private var isSaving = false

    private let presets: [Color] = [.coulerCream, .red, .orange, .yellow, .green, .blue]

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !isSaving
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    field(label: "Collection Name", text: $name)
                    field(label: "Season", text: $season)
                    field(label: "Designer Name / Brand", text: $designerName)
                    colorPickerSection

                    Divider().padding(.vertical, 8)

                    buttonRow
                }
                .padding(24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .background(Color.white)
            .navigationTitle("New Collection")
            .navigationBarTitleDisplayMode(.inline)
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

    private var colorPickerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Collection Cover Color").foregroundStyle(.coulerGray)
            HStack(spacing: 15) {
                ForEach(presets, id: \.self) { color in
                    Circle()
                        .fill(color)
                        .frame(height: 40)
                        .overlay(
                            Circle().stroke(
                                Color.primary, lineWidth: selectedColor == color ? 3 : 0)
                        )
                        .onTapGesture { selectedColor = color }
                }
                ColorPicker("", selection: $selectedColor).labelsHidden()
            }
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
                Text(isSaving ? "Saving…" : "Begin Collection")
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
            await viewModel.createCollection(
                name: name,
                season: season.isEmpty ? nil : season,
                designerName: designerName.isEmpty ? nil : designerName,
                coverColorHex: selectedColor.toARGBHexString(),
                userId: uid
            )
            isSaving = false
            dismiss()
        }
    }
}

#Preview {
    CollectionCreateView(viewModel: CollectionsViewModel())
        .environment(AuthManager(service: SupabaseAuthService()))
}
