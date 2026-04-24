//
//  DrawingCanvasView.swift
//  Atelier
//
//  Created by Emily Her on 4/22/26.
//
import SwiftUI
struct DrawingCanvasView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(.white)
                .frame(width: 650, height: 750)
                .shadow(radius:5)
            
            
            RoundedRectangle(cornerRadius: 25)
                .fill(.coulerCream)
                .frame(width: 585, height: 600)
            //                    .padding()
            VStack{
                Button("Import Sketch") {
                    //the upload code goes here and also lets put these views into claude to make the screns dynamic
                }
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.black, lineWidth: 2)
                        .frame(width: 150, height: 35)
                    
                ) // button overlay
            }.padding(.bottom,670)
             .padding(.leading,400)
             .foregroundStyle(.black) // vstack
        }
    } // var body
} // struct
    
    #Preview {
        DrawingCanvasView()
    }

