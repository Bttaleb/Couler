//
//  SearchHeaderView.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI

struct SearchHeaderView: View {
    @Environment(AuthManager.self) private var authManager
    @Binding var searchText: String // Add this binding
    
    var body: some View {
        ZStack {
            Color.white.edgesIgnoringSafeArea(.top).frame(height: 80)
            
            HStack(spacing: 0) {
                CoulerWordmark(markSize: 18, couToLerSpacing: -4)
                Spacer()
                
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .foregroundColor(.coulerCream)
                        .frame(width: 400, height: 40)
                    
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        // Functional TextField
                        TextField("Search collections...", text: $searchText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 14))
                    }
                    .padding(.horizontal, 15)
                    .frame(width: 400)
                }
                
                Spacer()
                
                Button {
                    Task { await authManager.signOut() }
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(.black)
                }
            }
            .padding(.horizontal, 40)
        }
    }
}

