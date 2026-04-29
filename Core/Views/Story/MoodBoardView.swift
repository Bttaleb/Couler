//
//  MoodBoardView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI
import PhotosUI

struct MoodboardItem: View {
    @Binding var item: MoodboardPhotos
    let onDelete: () -> Void
    
    var body: some View {
        item.image
            .resizable()
            .scaledToFit()
            .frame(width: 200)
            .scaleEffect(item.scale)
            .rotationEffect(item.rotation)
            .position(item.position)
            .contextMenu {
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Delete Photo", systemImage: "trash")
                } // label ending brace
            } // context menu
            .gesture(combinedGestures)
    } // var body ending brace
    
    private var combinedGestures: some Gesture {
        DragGesture()
            .onChanged { value in
                let gridSpacing: CGFloat = 20
                
                let snappedX = round(value.location.x / gridSpacing) * gridSpacing
                let snappedY = round(value.location.y / gridSpacing) * gridSpacing
                
                let minX: CGFloat = 100 // left-side boundary
                let maxX: CGFloat = 730 // right-side boundary
                let minY: CGFloat = 100 // top boundary
                let maxY: CGFloat = 600 // bottom boundary
                
                item.position = CGPoint(
                    x: max(minX, min(snappedX, maxX)),
                    y: max(minY, min(snappedY, maxY))
                ) // item position ending brace
            } // onchanged ending brace
            .simultaneously(with: RotationGesture().onChanged { item.rotation = $0 })
            .simultaneously(with: MagnificationGesture().onChanged { item.scale = $0 })
    } // moodboard item struct ending brace
} // struct ending brace

struct MoodboardView: View {
    @Binding var currentStep: Int
    @State private var isShowingDesignView = false
    @State private var items: [MoodboardPhotos] = []
    @State private var selectedPickerItems: [PhotosPickerItem] = []
        
    var body: some View {
        NavigationStack {
            ZStack {
                Color("coulerCream")
                    .ignoresSafeArea()
                
                VStack {
                    // The Moodboard Canvas
                    Spacer()
                    
                    HStack {
                        VStack (alignment: .leading) {
                            Text("Tell Your Story")
                                .font(.system(size: 30, weight: .bold, design: .default).width(.expanded))
                            Text("Currate the visual language of your collection")
                                .foregroundStyle(.gray)
                                .font(.system(size: 14, design: .default).width(.expanded))
                        } // header + subheader vstack ending brace
                        
                        Spacer()
                        
                        PhotosPicker(selection: $selectedPickerItems, matching: .images) {
                            Image(systemName: "plus.circle.fill").font(.system(size: 30))
                                .tint(Color.black)
                        } // photo picker ending brace
                    } // hstack ending brace
                    .padding(.horizontal, 40)
                    
                    
                    HStack (spacing: 35) {
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 4)
                            ForEach($items) { $item in
                                MoodboardItem(item: $item) {
                                    items.removeAll { $0.id == item.id }
                                } // moodboard item ending brace
                            } // for each ending brace
                        } // zstack ending brace
                        .frame(width: 830, height: 700)
                        .clipped()
                        NarrativeView()
                    } // hstack ending brace
                    
                    .onChange(of: selectedPickerItems) { oldValue, newItems in
                        Task {
                            for item in newItems {
                                if let data = try? await item.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    
                                    let newPhoto = MoodboardPhotos (
                                        image: Image(uiImage: uiImage),
                                        position: CGPoint(x: CGFloat.random(in: 100...300),y: CGFloat.random(in: 100...500))
                                    ) // new photo ending brace
                                    
                                    await MainActor.run {
                                        items.append(newPhoto)
                                    } // await ending brace
                                } // ui image ending brace
                            } // for item ending brace
                        } // task ending brace
                        
                        selectedPickerItems = []
                        
                    } // on changed ending brace
                    
                    Spacer()
                    
                    HStack {
                        Button {
                            withAnimation {
                                currentStep = 1
                            } // with animation ending brace
                            isShowingDesignView = true
                        } label: {
                            HStack {
                                Text("Continue to Design")
                                    .font(.system(size: 18, weight: .bold, design: .default).width(.expanded))
                                Image(systemName: "arrow.right")
                            } // hstack ending brace
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 15)
                            .buttonStyle(.bordered)
                            .background(Color.black)
                            .clipShape(RoundedRectangle(cornerRadius: 50))
                        } // label ending brace
                        .padding(.leading, 980)
                        .padding(.bottom, 15)
                        .navigationDestination(isPresented: $isShowingDesignView) {
                            DesignView(collectionId: UUID(), currentStep: $currentStep)
                        } // nav destination ending brace
                    } // hstack ending brace
                } // vstack ending brace
            } // zstack ending brace
        } // navstack ending brace
    } // var body ending brace
} // struct ending brace

#Preview {
    @Previewable @State var currentStep = 0
    MoodboardView(currentStep: $currentStep)
}
