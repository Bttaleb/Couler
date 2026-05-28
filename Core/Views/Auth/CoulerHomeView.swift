//
//  CoulerHomeView.swift
//  Atelier
//
//  Unauthenticated “home” — tap the wordmark to open sign in (see ContentView).
//

import SwiftUI

struct CoulerHomeView: View {
    var onWordmarkTapped: () -> Void

    var body: some View {
        ZStack {
            AuthBranding.page
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                Button(action: { onWordmarkTapped() }) {
                    CoulerWordmark()
                        .padding(28)
                        .frame(minWidth: 200, minHeight: 100)
                        .contentShape(Rectangle())
                }
                .buttonStyle(WordmarkButtonStyle())
                .accessibilityLabel("Log in")
                .accessibilityHint("Opens the sign in screen")
                
                LoginHint()
        

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    CoulerHomeView(onWordmarkTapped: {})
}
