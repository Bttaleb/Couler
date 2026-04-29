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
                .frame(height: 80)
            
            HStack(spacing: 0) {
                
                VStack(spacing: -4) {
                    Text("COU")
                    Text("LER")
                        .tracking(2)
                }
                .font(.system(size: 18, weight: .bold, design: .default).width(.expanded))
                
                Spacer()
                
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .foregroundColor(.coulerCream)
                        .frame(width: 400, height: 40)
                    
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("FEATURE COMING SOON")
                    }
                    .font(.system(size: 14))
                    .foregroundColor(.black)
                }
                
                Spacer()
            }
            .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    SearchHeaderView()
}
