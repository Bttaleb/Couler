//
//  NewCollectionPopup.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import Combine
import SwiftUI

struct NewCollectionView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var isPresented: Bool
    /// Collection name, season label, designer / brand (stored as collection narrative when created).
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

    var body: some View {
        NavigationStack {
            ZStack {
                Color.white.edgesIgnoringSafeArea(.all)

                VStack(spacing: 60) {
                    HStack(spacing: 100) {
                        VStack(alignment: .leading, spacing: 75) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Collection Name")
                                    .foregroundStyle(.coulerGray)

                                TextField("", text: $collectionName)
                                    .padding(15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.coulerCream)
                                    )  // overlay ending brace
                                    .frame(maxWidth: .infinity)
                                    .onReceive(Just(collectionName)) { _ in
                                        collectionLimit(textLimit)
                                    }  // on receive ending brace

                            }  // collection name vstack ending brace

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Season")
                                    .foregroundStyle(.coulerGray)

                                TextField("", text: $seasonName)
                                    .padding(15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.coulerCream)
                                    )  // background ending brace
                                    .frame(maxWidth: .infinity)
                                    .onReceive(Just(seasonName)) { _ in
                                        seasonLimit(textLimit)
                                    }  // on receive ending brace
                            }  // season vstack ending brace
                        }  // collection & season ending brace

                        VStack(alignment: .leading, spacing: 75) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Designer Name / Brand")
                                    .foregroundStyle(.coulerGray)

                                TextField("", text: $designerName)
                                    .padding(15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.coulerCream)
                                    )  // overlay ending brace
                                    .frame(maxWidth: .infinity)
                                    .onReceive(Just(designerName)) { _ in
                                        designerLimit(textLimit)
                                    }  // on receive ending brace
                            }  // vstack ending brace

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Collection Cover Color")
                                    .foregroundStyle(.coulerGray)
                                HStack(spacing: 15) {
                                    ForEach(presets, id: \.self) { color in
                                        Circle()
                                            .fill(color)
                                            .frame(height: 40)
                                            .overlay(
                                                Circle()
                                                    .stroke(
                                                        Color.primary,
                                                        lineWidth: selectedColor == color ? 3 : 0)
                                            )  // overlay ending parenthesis
                                            .onTapGesture {
                                                selectedColor = color
                                            }  // on tap ending brace
                                    }  // for each ending brace
                                    ColorPicker("", selection: $selectedColor)
                                        .scaleEffect(CGSize(width: 1, height: 1))
                                        .labelsHidden()
                                }  // hstack ending brace
                            }  // vstack ending brace
                        }  // collection & designer hstack ending brace
                    }.padding(.horizontal, 40)
                    // hstack ending brace

                    Divider()
                        .frame(width: 800)

                    HStack(spacing: 40) {
                        Button {
                            withAnimation {
                                isPresented = false
                            }
                        } label: {
                            Text("Cancel")
                                .padding(.horizontal, 35)
                                .foregroundStyle(Color.black)
                        }  // cancel button ending brace
                        .buttonStyle(.bordered)
                        .background(Color.coulerCream)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button {
                            let name = collectionName.trimmingCharacters(
                                in: .whitespacesAndNewlines)
                            guard !name.isEmpty else { return }
                            onBegin(
                                name,
                                seasonName.trimmingCharacters(in: .whitespacesAndNewlines),
                                designerName.trimmingCharacters(in: .whitespacesAndNewlines),
                                selectedColor.toARGBHexString()!
                            )
                        } label: {
                            Text("Begin Collection")
                                .padding(.horizontal, 35)
                                .foregroundStyle(Color.white)
                        }
                        .buttonStyle(.bordered)
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }  // button hstack ending brace
                }  // vstack ending brace
                .onAppear {
                    collectionName = ""
                    seasonName = ""
                    designerName = ""
                    selectedColor = presets[0]
                }
            }  // zstack ending brace
        }  // navstack ending brace
    }  // var body ending brace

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
