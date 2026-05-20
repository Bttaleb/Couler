//
//  SearchHeaderView.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI

struct SearchHeaderView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Binding var searchText: String
    @Binding var isProfilePresented: Bool

    private var horizontalPadding: CGFloat {
        horizontalSizeClass == .compact ? 16 : 28
    }

    var body: some View {
        ZStack {
            Color.white.edgesIgnoringSafeArea(.top).frame(height: 80)

            HStack(spacing: 16) {
                CoulerWordmark(markSize: 18, couToLerSpacing: -4)

                Group {
                    if horizontalSizeClass == .compact {
                        searchFieldCapsule.frame(maxWidth: .infinity)
                    } else {
                        // Capsule capped ~400 pt (matches older header), centered in leftover space between wordmark and profile.
                        Spacer(minLength: 8)
                        searchFieldCapsule.frame(maxWidth: 400)
                        Spacer(minLength: 8)
                    }
                }

                Button {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.92)) {
                        isProfilePresented = true
                    }
                } label: {
                    Image(systemName: "person.fill")
                        .foregroundColor(.black)
                }
                .padding(.leading, 4)
                .accessibilityLabel("Profile")
            }
            .padding(.horizontal, horizontalPadding)
        }
    }

    private var searchFieldCapsule: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            TextField("Search", text: $searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 14))
        }
        .padding(.horizontal, 15)
        .frame(height: 40)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.coulerCream)
        )
    }
}
