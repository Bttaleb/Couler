//
//  GarmentTagView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//
import SwiftUI

struct GarmentTagView: View {
    var body: some View {
        ZStack {
            Rectangle()
                .foregroundStyle(.white)
                .clipShape(.rect(cornerRadius: 20))
                .frame(width: 360, height: 370)
            
            Text("Looks Details")
                .bold()
                .font(.system(size: 30, weight: .bold, design: .default).width(.expanded))
                .padding(.bottom,300)
                .padding(.trailing,40)
            
            Text("""
            Document the process using the 
            tools below
            """)
            .font(.system(size:15))
            .padding(.trailing,50)
            .foregroundStyle(.coulerGray)
            .padding(.bottom,200)
            .multilineTextAlignment(.leading)
            
           GarmentTagModel()
                .frame(width: 320,height: 250)
                .padding(.top,100)
        }
    }
}
#Preview {
    GarmentTagView()
}
