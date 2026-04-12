//
//  ContentView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AuthManager.self) private var authManager
    
    var body: some View {
        Group {
            switch authManager.authState {
            case .notDetermined:
                ProgressView()
            case .notAuthenticated:
                LoginView()
            case .authenticated:
                VStack {
                    Image(systemName: "globe")
                        .imageScale(.large)
                        .foregroundStyle(.tint)
                    Text("Hello, world!")
                    Button("Sign out") {
                        Task { await authManager.signOut() }
                    }
                }
                .padding()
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
