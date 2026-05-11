//
//  SearchHeaderView.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI

struct SearchHeaderView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Binding var searchText: String

    private var horizontalPadding: CGFloat {
        horizontalSizeClass == .compact ? 16 : 28
    }

    var body: some View {
        ZStack {
            Color.white.edgesIgnoringSafeArea(.top).frame(height: 80)

            HStack(spacing: 16) {
                CoulerWordmark(markSize: 18, couToLerSpacing: -4)

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)

                    TextField("Search collections...", text: $searchText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 14))
                }
                .padding(.horizontal, 15)
                .frame(height: 40)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.coulerCream)
                )

                Button {
                    Task { await authManager.signOut() }
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(.black)
                }
                .padding(.leading, 4)
            }
            .padding(.horizontal, horizontalPadding)
        }
    }
}

