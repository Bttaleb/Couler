//
//  ContentView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AuthManager.self) private var authManager  // Setup authManager for user environment

    var body: some View {
        Group {
            switch authManager.authState {
            case .notDetermined:
                ProgressView()
            case .notAuthenticated:
                LoginView()
            case .authenticated:
                TabView {
                    CollectionLibView()
                        .tabItem { Label("Collections", systemImage: "square.stack.3d.up") }
                    FabricsLibView()
                        .tabItem { Label("Fabrics", systemImage: "square.grid.2x2") }
                }
            }
        }
        // attach task to group to configure user's auth state
        .task { await authManager.getAuthState() }
        //get auth state from service and update authState property to redraw corresponding view
    }
}

#Preview {
    ContentView()
        .environment(AuthManager(service: SupabaseAuthService()))
}
