//
//  NewCollectionPopup.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI

struct NewCollectionView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Binding var isPresented: Bool


    var onBegin:
        (
            _ collectionName: String, _ seasonName: String, _ designerName: String,
            _ coverColorHex: String
        ) -> Void
    @AppStorage("collection name") public var collectionName: String = ""
    @AppStorage("designer name") public var designerName: String = ""
    @AppStorage("season name") public var seasonName: String = ""

    @State private var selectedColor: Color = .yellow
    let textLimit = 30
    private let presets: [Color] = [.coulerCream, .red, .orange, .yellow, .green, .blue]

    private var columnSpacing: CGFloat { horizontalSizeClass == .regular ? 28 : 20 }
    private var rowSpacing: CGFloat { horizontalSizeClass == .regular ? 28 : 22 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Create a Collection")
                    .font(.system(size: 28, weight: .bold))
                    .fontWidth(.expanded)
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 4)

                Group {
                    if horizontalSizeClass == .regular {
                        HStack(alignment: .top, spacing: columnSpacing) {
                            leftFieldsColumn
                                .frame(maxWidth: .infinity, alignment: .leading)
                            rightFieldsColumn
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: rowSpacing) {
                            leftFieldsColumn
                            rightFieldsColumn
                        }
                    }
                }

                Divider()
                    .padding(.vertical, 8)

                buttonRow
            }
            .padding(.horizontal, horizontalSizeClass == .regular ? 32 : 22)
            .padding(.vertical, horizontalSizeClass == .regular ? 28 : 22)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.hidden)
        .background(Color.white)
        .onAppear {
            collectionName = ""
            seasonName = ""
            designerName = ""
            selectedColor = presets[0]
        }
    }

    private var leftFieldsColumn: some View {
        VStack(alignment: .leading, spacing: rowSpacing) {
            labeledField(title: "Collection Name", text: $collectionName) {
                collectionLimit(textLimit)
            }
            labeledField(title: "Season", text: $seasonName) {
                seasonLimit(textLimit)
            }
        }
    }

    private var rightFieldsColumn: some View {
        VStack(alignment: .leading, spacing: rowSpacing) {
            labeledField(title: "Designer Name / Brand", text: $designerName) {
                designerLimit(textLimit)
            }
            colorPickerSection
        }
    }

    private func labeledField(title: String, text: Binding<String>, onChange: @escaping () -> Void)
        -> some View
    {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .foregroundStyle(.coulerGray)
            TextField("", text: text)
                .padding(15)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.coulerCream))
                .frame(maxWidth: .infinity)
                .onChange(of: text.wrappedValue) { _, _ in
                    onChange()
                }
        }
    }

    private var colorPickerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Collection Cover Color")
                .foregroundStyle(.coulerGray)
                .fontWeight(.regular)
    
            HStack(spacing: 12) {
                ForEach(presets, id: \.self) { color in
                    Circle()
                        .fill(color)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Circle()
                                .stroke(Color.primary, lineWidth: selectedColor == color ? 3 : 0)
                        )
                        .onTapGesture { selectedColor = color }
                }
                ColorPicker("", selection: $selectedColor)
                    .labelsHidden()
                    .scaleEffect(1.05)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var buttonRow: some View {
        let nameReady = !collectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return HStack(spacing: 16) {
            Button {
                withAnimation { isPresented = false }
            } label: {
                Text("Cancel")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Color.black)
                    .background(Color.coulerCream)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                let name = collectionName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty else { return }
                onBegin(
                    name,
                    seasonName.trimmingCharacters(in: .whitespacesAndNewlines),
                    designerName.trimmingCharacters(in: .whitespacesAndNewlines),
                    selectedColor.toARGBHexString()!
                )
            } label: {
                Text("Begin Collection")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Color.white)
                    .background(nameReady ? Color.black : Color.gray.opacity(0.45))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(!nameReady)
        }
    }

    func collectionLimit(_ upper: Int) {
        if collectionName.count > upper {
            collectionName = String(collectionName.prefix(upper))
        }  // if statement ending brace
    }  // func ending brace

    func designerLimit(_ upper: Int) {
        if designerName.count > upper {
            designerName = String(designerName.prefix(upper))
        }  // if statement ending brace
    }  // func ending brace

    func seasonLimit(_ upper: Int) {
        if seasonName.count > upper {
            seasonName = String(seasonName.prefix(upper))
        }  // if statement ending brace
    }  // func ending brace
}  // struct ending brace

#Preview {
    NewCollectionView(
        isPresented: .constant(true),
        onBegin: { name, season, designer, color in
            print("onBegin \(name) \(season) \(designer) \(color)")
        }
    )
}
