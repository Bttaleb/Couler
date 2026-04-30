//
//  ContentView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AuthManager.self) private var authManager  // Setup authManager for user environment
    @State private var showLogin = false
    @State private var currentStep = 0

    var body: some View {
        GeometryReader { geo in
            content
                .environment(\.screenSize, geo.size)
        }
    }

    @ViewBuilder
    private var content: some View {
        Group {
            switch authManager.authState {
            case .notDetermined:
                ProgressView()
            case .notAuthenticated:
                ZStack {
                    if showLogin {
                        LoginView(
                            onBackToHome: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                                    showLogin = false
                                }
                            }
                        )
                        // Slide only
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing),
                                removal: .move(edge: .trailing)
                            )
                        )
                    } else {
                        CoulerHomeView {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                                showLogin = true
                            }
                        }
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .leading),
                                removal: .move(edge: .leading)
                            )
                        )
                    }
                }
            case .authenticated:
                TabView {
                    CollectionListView(currentStep: $currentStep)
                        .tabItem { Label("Collections", systemImage: "square.stack.3d.up") }
                    FabricsLibView()
                        .tabItem { Label("Fabrics", systemImage: "square.grid.2x2") }
                }
            }
        }
        // attach task to group to configure user's auth state
        .task { await authManager.getAuthState() }
        // After sign out only: return to the welcome screen, not on every notAuthenticated refresh
        .onChange(of: authManager.authState) { old, new in
            if old == .authenticated && new == .notAuthenticated {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { showLogin = false }
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthManager(service: SupabaseAuthService()))
}
