import Foundation
import SwiftUI

struct GarmentsCreateView: View {
    @Environment(\.dismiss) private var dismiss

    let viewModel: GarmentsViewModel

    @State private var name = ""
    @State private var type: Garment.GarmentType = .top
    @State private var errorMessage: String? = nil
    @State private var isSaving = false

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !isSaving
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    field(label: "Garment Name", text: $name)
                    typePicker

                    if let msg = errorMessage {
                        Text(msg)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }

                    buttonRow
                }
                .padding(24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("New Garment")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Add custom garment")
                .font(.title2)
                .fontWeight(.bold)
            Text("Introduce your garments")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var typePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Type").foregroundStyle(.coulerGray)
            Picker("Type", selection: $type) {
                ForEach(Garment.GarmentType.allCases, id: \.self) { type in
                    Text(type.rawValue.capitalized).tag(type)
                }
            }
            .pickerStyle(.wheel)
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
                Text(isSaving ? "Saving…" : "Add Garment")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(Color.white)
                    .background(canSave ? Color.black : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!canSave)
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

    private func save() {
        errorMessage = nil
        isSaving = true
        Task {
            let newId = await viewModel.createGarment(
                name: name,
                type: type
            )
            isSaving = false
            if newId != nil {
                dismiss()
            } else {
                errorMessage = viewModel.error ?? "Couldn't save. Try again."
            }
        }
    }
}

#Preview {
    let vm = GarmentsViewModel(looksId: UUID())
    vm.isPreview = true
    return GarmentsCreateView(viewModel: vm)
}
