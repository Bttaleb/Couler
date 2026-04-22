//
//  SearchHeaderView.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI

struct SearchHeaderView: View {
    var body: some View {
        ZStack {
            Color.white
                .edgesIgnoringSafeArea(.top)
                .frame(width: 1380, height: 60)
            VStack {
                Text("COU")
                Text("LER")
                    .tracking(2)
            } // vstack ending brace
            .font(.system(size: 18, weight: .bold, design: .default).width(.expanded))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 15)
            
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .foregroundColor(.coulerCream)
                    .frame(width: 400, height: 40)
                
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("NOT FUNCTIONING")
                } // hstack ending brace
            } // search bar zstack ending brace
        } // zstack ending brace
    } // var body ending brace
} // struct ending brace

#Preview {
    SearchHeaderView()
}
