//
//  MoodBoardView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI
import PhotosUI

struct MoodboardItem: View {
    @Binding var item: UserPhotos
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
                
                let minX: CGFloat = 135 // left-side boundary
                let maxX: CGFloat = 585 // right-side boundary
                let minY: CGFloat = 110 // top boundary
                let maxY: CGFloat = 850 // bottom boundary
                
                item.position = CGPoint(
                    x: max(minX, min(snappedX, maxX)),
                    y: max(minY, min(snappedY, maxY))
                ) // item position ending brace
            }
            .simultaneously(with: RotationGesture().onChanged { item.rotation = $0 })
            .simultaneously(with: MagnificationGesture().onChanged { item.scale = $0 })
    } // moodboard item struct ending brace
} // moodboard item ending brace

struct MoodboardView: View {
    @State private var items: [UserPhotos] = []
    @State private var selectedPickerItems: [PhotosPickerItem] = []
        
    var body: some View {
        ZStack {
            VStack (spacing: 0) {
                // The Moodboard Canvas
                PhotosPicker(selection: $selectedPickerItems, matching: .images) {
                    Image(systemName: "plus.circle.fill").font(.system(size: 30))
                } // photo picker ending brace
                .padding(.leading, 1230)
                
                HStack {
                    ZStack {
                        Color.coulerCream
                            .edgesIgnoringSafeArea(.bottom)
                        
                        ForEach($items) { $item in
                            MoodboardItem(item: $item) {
                                items.removeAll { $0.id == item.id }
                            } // moodboard item ending brace
                        } // for each ending brace
                    } // zstack ending brace
                    
                    NarrativeView()
                    
                } // hstack ending brace
                .onChange(of: selectedPickerItems) { oldValue, newItems in
                    Task {
                        for item in newItems {
                            if let data = try? await item.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                
                                let newPhoto = UserPhotos (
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
            } // vstack ending brace
        } // zstack ending brace
    } // var body ending brace
} // struct ending brace

#Preview {
    MoodboardView()
}
