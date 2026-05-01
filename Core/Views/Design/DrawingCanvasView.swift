//
//  DrawingCanvaView.swift
//  Atelier
//
//  Created by Emily Her on 4/24/26.
//

import SwiftUI
import PhotosUI

struct SketchItem: View {
    @Binding var sketches: UserSketches
    let onDelete: () -> Void
    
    var body: some View {
        sketches.image
            .resizable()
            .scaledToFit()
            .frame(width: 200)
            .scaleEffect(sketches.scale)
            .rotationEffect(sketches.rotation)
            .position(sketches.position)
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
                
                let minX: CGFloat = 130 // left-side boundary
                let maxX: CGFloat = 460 // right-side boundary
                let minY: CGFloat = 115 // top boundary
                let maxY: CGFloat = 500 // bottom boundary
                
                sketches.position = CGPoint(
                    x: max(minX, min(snappedX, maxX)),
                    y: max(minY, min(snappedY, maxY))
                ) // item position ending brace
            }
            .simultaneously(with: RotationGesture().onChanged { sketches.rotation = $0 })
            .simultaneously(with: MagnificationGesture().onChanged { sketches.scale = $0 })
    } // moodboard item struct ending brace
} // struct ending brace

struct DrawingCanvasView: View {
    @State private var sketches: [UserSketches] = []
    @State private var selectedPickerSketches: [PhotosPickerItem] = []
    
    var body: some View {
        ZStack {
            backgroundCard
            
            canvasArea
            
            VStack {
                HStack {
                    Spacer()
                    importButton
                } // hstack ending brace
                .padding(.top, 25)
                .padding(.trailing, 50)
                Spacer()
            } // vstack ending brace
        } // zstack ending brace
        .frame(width: 650, height: 750)
        .onChange(of: selectedPickerSketches) { oldValue, newItems in
            handlePickerChange(newItems)
        } // on change ending brace
    } // var body ending brace
    
    
    private var backgroundCard: some View {
        RoundedRectangle(cornerRadius: 25)
            .fill(.white)
            .shadow(radius: 5)
    }
    
    private var canvasArea: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(.coulerCream)
                .frame(width: 585, height: 600)
            
            ForEach($sketches) { $sketch in
                SketchItem(sketches: $sketch) {
                    sketches.removeAll { $0.id == sketch.id }
                }
            }
        }
        .frame(width: 585, height: 600)
        .clipped()
    }
    
    private var importButton: some View {
        PhotosPicker(selection: $selectedPickerSketches, matching: .images) {
            Text("Import Sketch")
                .font(.system(size: 14, weight: .medium))
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.black, lineWidth: 1)
                )
        }
        .foregroundStyle(.black)
    }
        
    private func handlePickerChange(_ items: [PhotosPickerItem]) {
        Task {
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    
                    let newPhoto = UserSketches(
                        image: Image(uiImage: uiImage),
                        position: CGPoint(x: 300, y: 300)
                    )
                    
                    await MainActor.run {
                        sketches.append(newPhoto)
                    }
                }
            }
            
            selectedPickerSketches = []
        }
    }
}

#Preview {
    DrawingCanvasView()
}

