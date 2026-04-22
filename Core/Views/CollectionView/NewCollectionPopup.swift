//
//  NewCollectionPopup.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI

struct NewCollectionPopup: View {
    @Environment(\.dismiss) var dismiss
    @Binding var isPresented: Bool
    var onBegin: () -> Void
    @State public var collectionName: String
    @State public var designerName: String
    @State public var seasonName: String
    @State private var selectedColor: Color = .yellow
    private let presets: [Color] = [.coulerCream, .red, .orange, .yellow, .green, .blue]
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.white.edgesIgnoringSafeArea(.all)
                
                VStack (spacing: 60) {
                    HStack (spacing: 100) {
                        VStack (alignment: .leading, spacing: 75) {
                            VStack (alignment: .leading, spacing: 8) {
                                Text("Collection Name")
                                    .foregroundStyle(.coulerGray)
                                
                                TextField("", text: $collectionName)
                                    .padding(15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.coulerCream)
                                    ) // overlay ending brace
                                    .frame(width: 400)
                            } // collection name vstack ending brace
                            
                            VStack (alignment: .leading, spacing: 8) {
                                Text("Season")
                                    .foregroundStyle(.coulerGray)
                                
                                TextField("", text: $seasonName)
                                    .padding(15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.coulerCream)
                                    ) // overlay ending brace
                                    .frame(width: 400)
                            } // season vstack ending brace
                        } // collection & season ending brace
                        
                        VStack (alignment: .leading, spacing: 75) {
                            VStack (alignment: .leading, spacing: 8) {
                                Text("Designer Name / Brand")
                                    .foregroundStyle(.coulerGray)
                                
                                TextField("", text: $designerName)
                                    .padding(15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.coulerCream)
                                    ) // overlay ending brace
                                    .frame(width: 400)
                            } // vstack ending brace
                            
                            VStack (alignment: .leading, spacing: 8) {
                                Text("Collection Cover Color")
                                    .foregroundStyle(.coulerGray)
                                HStack (spacing: 15) {
                                    ForEach(presets, id: \.self) { color in
                                        Circle()
                                            .fill(color)
                                            .frame(height: 40)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.primary, lineWidth: selectedColor == color ? 3 : 0)
                                            ) // overlay ending parenthesis
                                            .onTapGesture {
                                                selectedColor = color
                                            } // on tap ending brace
                                    } // for each ending brace
                                    ColorPicker("", selection: $selectedColor)
                                        .scaleEffect(CGSize(width: 1, height: 1))
                                        .labelsHidden()
                                } // hstack ending brace
                            } // vstack ending brace
                        } // collection & designer hstack ending brace
                    } // hstack ending brace
                    
                    Divider()
                        .frame(width: 800)
                    
                    HStack (spacing: 40) {
                        Button {
                            withAnimation {
                                isPresented = false
                            }
                        } label: {
                            Text("Cancel")
                                .padding(.horizontal, 35)
                                .foregroundStyle(Color.black)
                        } // cancel button ending brace
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.roundedRectangle(radius: 12))
                        .background(Color.coulerCream)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            onBegin()
                        } label: {
                            Text("Begin Collection")
                                .padding(.horizontal, 35)
                                .foregroundStyle(Color.white)
                        }
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.roundedRectangle(radius: 12))
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    } // button hstack ending brace
                } // vstack ending brace
            } // zstack ending brace
        } // navstack ending brace
    } // var body ending brace
}

#Preview {
    NewCollectionPopup(
        isPresented: .constant(true),
        onBegin: {
            print("onBegin clicked in preview")
        },
        collectionName: "",
        designerName: "",
        seasonName: "")
}
